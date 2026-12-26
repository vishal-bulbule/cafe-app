#!/usr/bin/env bash
# Puts the café and the payments service on your cluster. Create the cluster first (console: Kubernetes Engine > Create > Autopilot).
set -euo pipefail

PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
REGION=us-central1
CLUSTER=${CLUSTER:-cafe}
REPO=${REPO:-cafe-tracing}
IMAGE=$REGION-docker.pkg.dev/$PROJECT_ID/$REPO/cafe-app:v1

echo "1/5 Turn on the APIs"
gcloud services enable container.googleapis.com cloudbuild.googleapis.com \
  artifactregistry.googleapis.com

echo "2/5 A place for the image"
gcloud artifacts repositories describe "$REPO" --location=$REGION >/dev/null 2>&1 ||
  gcloud artifacts repositories create "$REPO" --repository-format=docker --location=$REGION

echo "3/5 Build the image with Cloud Build"
gcloud builds submit --tag "$IMAGE" .

echo "4/5 Get the credentials for the cluster"
gcloud container clusters get-credentials "$CLUSTER" --region=$REGION

echo "5/5 Deploy the café and payments to the prod namespace"
kubectl create namespace prod --dry-run=client -o yaml | kubectl apply -f -
kubectl -n prod create secret generic cafe-payment --from-literal=key=demo-key \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl kustomize k8s/prod | sed "s|image: cafe-app|image: $IMAGE|" | kubectl apply -f -
kubectl -n prod rollout status deployment/cafe-app --timeout=10m
kubectl -n prod rollout status deployment/payments --timeout=10m
echo "The café and payments are running"
