#!/usr/bin/env bash
# Pretend customers for prod: a Cloud Run job, 2 orders a second. It stops by itself after an hour.
set -euo pipefail
: "${PROJECT_ID:?}"
P="--project=$PROJECT_ID --region=us-central1"

URL=$(gcloud run services describe capstone-prod $P --format='value(status.url)')
IMAGE=$(gcloud run services describe capstone-staging $P --format='value(spec.template.spec.containers[0].image)')

gcloud run jobs deploy capstone-traffic $P --image="$IMAGE" --command=python --args=traffic.py \
  --set-env-vars="CAFE_URL=$URL,ORDERS_PER_SECOND=2" --task-timeout=1h --max-retries=0 \
  --service-account="capstone-run@$PROJECT_ID.iam.gserviceaccount.com"
