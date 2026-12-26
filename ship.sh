#!/usr/bin/env bash
# Send this folder to Cloud Build. In a team, a trigger on the main branch does this for you.
set -euo pipefail
: "${PROJECT_ID:?}"
TAG=$(date +%m%d-%H%M%S)

echo "Shipping $TAG"
gcloud builds submit --project="$PROJECT_ID" --region=us-central1 \
  --config=cloudbuild.yaml --substitutions="_TAG=$TAG" \
  --gcs-source-staging-dir="gs://capstone-source-$PROJECT_ID/builds" .
