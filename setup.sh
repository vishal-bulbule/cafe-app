#!/usr/bin/env bash
# Builds the café on GKE. Run it once: bash setup.sh
set -euo pipefail
PROJECT_ID=${PROJECT_ID:-$(gcloud config get-value project 2>/dev/null)}
REGION=${REGION:-us-central1}
CLUSTER=${CLUSTER:-cafe}
REPO=${REPO:-cafe-monitoring}
IMAGE=$REGION-docker.pkg.dev/$PROJECT_ID/$REPO/cafe-app:v1

echo "1/5 Turn on the APIs"
gcloud services enable --project="$PROJECT_ID" container.googleapis.com cloudbuild.googleapis.com \
  artifactregistry.googleapis.com logging.googleapis.com monitoring.googleapis.com bigquery.googleapis.com

echo "2/5 A shelf for the container image"
gcloud artifacts repositories describe "$REPO" --project="$PROJECT_ID" --location="$REGION" >/dev/null 2>&1 ||
  gcloud artifacts repositories create "$REPO" --project="$PROJECT_ID" --location="$REGION" --repository-format=docker

echo "3/5 Build the image with Cloud Build"
gcloud builds submit --project="$PROJECT_ID" --region="$REGION" --tag="$IMAGE" --quiet .

echo "4/5 A GKE Autopilot cluster (about 6 to 8 minutes)"
gcloud container clusters describe "$CLUSTER" --project="$PROJECT_ID" --region="$REGION" >/dev/null 2>&1 ||
  gcloud container clusters create-auto "$CLUSTER" --project="$PROJECT_ID" --region="$REGION"
gcloud container clusters get-credentials "$CLUSTER" --project="$PROJECT_ID" --region="$REGION"

echo "5/5 Start payments and the café"
sed "s|IMAGE|$IMAGE|" payments.yaml | kubectl apply -f -
sed "s|IMAGE|$IMAGE|" cafe.yaml | kubectl apply -f -
kubectl rollout status deployment/payments --timeout=10m
kubectl rollout status deployment/cafe-app --timeout=10m
kubectl wait service/cafe-app --for=jsonpath='{.status.loadBalancer.ingress[0].ip}' --timeout=5m
echo "Done. The café is at http://$(kubectl get service cafe-app -o jsonpath='{.status.loadBalancer.ingress[0].ip}')"
