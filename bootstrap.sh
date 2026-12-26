#!/usr/bin/env bash
# The only things we make by hand. Everything else is in terraform/.
set -euo pipefail
: "${PROJECT_ID:?}"

echo "1/3 Turn on the APIs"
gcloud services enable --project="$PROJECT_ID" \
  run.googleapis.com cloudbuild.googleapis.com clouddeploy.googleapis.com \
  artifactregistry.googleapis.com monitoring.googleapis.com iam.googleapis.com \
  cloudresourcemanager.googleapis.com

echo "2/3 A bucket for Terraform's memory, the state"
gcloud storage buckets create "gs://$PROJECT_ID-capstone-tfstate" --project="$PROJECT_ID" \
  --location=us-central1 --uniform-bucket-level-access --public-access-prevention

echo "3/3 Keep old versions of the state"
gcloud storage buckets update "gs://$PROJECT_ID-capstone-tfstate" --versioning
