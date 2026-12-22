#!/usr/bin/env bash
# Builds the starting point: image shelf, two service accounts, the first deploy, pretend customers.
set -euo pipefail

PROJECT=$(gcloud config get-value project 2>/dev/null)
REGION=us-central1
BRANCH=$(git branch --show-current)

echo "1/5 Turn on the APIs we need"
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com monitoring.googleapis.com

echo "2/5 A shelf for our container images"
gcloud artifacts repositories describe cafe --location=$REGION >/dev/null 2>&1 \
  || gcloud artifacts repositories create cafe --repository-format=docker --location=$REGION

echo "3/5 Two service accounts: cafe-run runs the app, cafe-build builds and deploys it"
for sa in cafe-run cafe-build; do
  gcloud iam service-accounts describe $sa@$PROJECT.iam.gserviceaccount.com >/dev/null 2>&1 \
    || gcloud iam service-accounts create $sa
done
for role in roles/run.developer roles/logging.logWriter roles/artifactregistry.writer roles/storage.objectViewer; do
  gcloud projects add-iam-policy-binding $PROJECT --condition=None --role=$role \
    --member=serviceAccount:cafe-build@$PROJECT.iam.gserviceaccount.com >/dev/null
done
gcloud iam service-accounts add-iam-policy-binding cafe-run@$PROJECT.iam.gserviceaccount.com \
  --member=serviceAccount:cafe-build@$PROJECT.iam.gserviceaccount.com --role=roles/iam.serviceAccountUser >/dev/null

echo "4/5 A trigger: every push to branch $BRANCH runs cloudbuild-run.yaml. First deploy: run it once"
gcloud builds triggers describe cafe-shop-ci --region=$REGION >/dev/null 2>&1 \
  || gcloud builds triggers create github --name=cafe-shop-ci --region=$REGION \
       --repository=projects/$PROJECT/locations/$REGION/connections/github-cafe/repositories/vishal-bulbule-cafe-app \
       --branch-pattern="^$BRANCH\$" --build-config=cloudbuild-run.yaml \
       --service-account=projects/$PROJECT/serviceAccounts/cafe-build@$PROJECT.iam.gserviceaccount.com
gcloud builds triggers run cafe-shop-ci --region=$REGION --branch=$BRANCH >/dev/null
echo "Waiting for the first build to deploy the café (about 2 minutes)"
until URL=$(gcloud run services describe cafe-shop --region=$REGION --format='value(status.url)' 2>/dev/null) && [ -n "$URL" ]; do
  sleep 10
done
echo "The café is live at $URL (private: only accounts with the invoker role may call it)"
for who in serviceAccount:cafe-run@$PROJECT.iam.gserviceaccount.com user:$(gcloud config get-value account 2>/dev/null); do
  gcloud run services add-iam-policy-binding cafe-shop --region=$REGION --member=$who --role=roles/run.invoker >/dev/null
done

echo "5/5 Pretend customers: a Cloud Run job, 2 orders a second"
IMAGE=$(gcloud run services describe cafe-shop --region=$REGION --format='value(spec.template.spec.containers[0].image)')
gcloud run jobs deploy cafe-shop-traffic --region=$REGION --image=$IMAGE --command=python --args=traffic.py \
  --set-env-vars=CAFE_URL=$URL,ORDERS_PER_SECOND=2 --task-timeout=3h --max-retries=0 \
  --service-account=cafe-run@$PROJECT.iam.gserviceaccount.com
gcloud run jobs execute cafe-shop-traffic --region=$REGION --async