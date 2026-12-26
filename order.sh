#!/usr/bin/env bash
# Order one thing. Usage: ./order.sh staging "Masala Chai"
set -euo pipefail
: "${PROJECT_ID:?}"
URL=$(gcloud run services describe "capstone-$1" --project="$PROJECT_ID" --region=us-central1 --format='value(status.url)')
curl -s "$URL/order" -H "Authorization: Bearer $(gcloud auth print-identity-token)" \
  -H "Content-Type: application/json" -d "{\"item\": \"$2\"}"
