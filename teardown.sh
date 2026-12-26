#!/usr/bin/env bash
# Remove everything: pretend customers, pipeline, then the building, then Terraform's memory.
set -euo pipefail
: "${PROJECT_ID:?}"
P="--project=$PROJECT_ID --region=us-central1 --quiet"

gcloud run jobs delete capstone-traffic $P
gcloud deploy delete --file=clouddeploy.yaml --force $P
terraform -chdir=terraform destroy
gcloud storage rm -r -a "gs://$PROJECT_ID-capstone-tfstate"
