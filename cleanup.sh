#!/usr/bin/env bash
# Deletes everything this video creates, by exact name.
#   bash cleanup.sh            shows what is still there, deletes nothing
#   bash cleanup.sh --delete   deletes it (safe to run twice)
set -uo pipefail
PROJECT_ID=${PROJECT_ID:-$(gcloud config get-value project 2>/dev/null)}
REGION=${REGION:-us-central1}
CLUSTER=${CLUSTER:-cafe}
REPO=${REPO:-cafe-monitoring}
METRIC=${METRIC:-cafe_failed_orders}
SINKS=${SINKS:-"cafe-errors-bq cafe-all-gcs"}
DATASET=${DATASET:-cafe_logs}
BUCKET=${BUCKET:-$PROJECT_ID-cafe-logs}
POLICIES=${POLICIES:-"Café: failed orders|Café checkout is down|Café page is down"}
CHECKS=${CHECKS:-"Café page|Café checkout"}
DASHBOARD=${DASHBOARD:-Café health}
CHANNEL=${CHANNEL:-Café on-call}
MODE=${1:-}
P="--project=$PROJECT_ID"
LEFT=0

# item <what> <describe command> -- <delete command>
item() {
  local what=$1; shift; local look=(); while [ "$1" != -- ]; do look+=("$1"); shift; done; shift
  if "${look[@]}" >/dev/null 2>&1; then
    if [ "$MODE" = --delete ] && "$@" >/dev/null 2>&1; then echo "deleted  $what"; else echo "exists   $what"; LEFT=$((LEFT + 1)); fi
  else echo "gone     $what"; fi
}

# named <what> <names separated by |> <gcloud group...>: Monitoring objects have ids, so look the id up by exact name
named() {
  local what=$1 names=$2; shift 2; local name id ids list=list
  [ "$2" = uptime ] && list=list-configs
  while IFS= read -r name; do
    ids=$(gcloud "$@" $list $P --format='csv[no-heading,separator="|"](name,displayName)' 2>/dev/null | awk -F'|' -v n="$name" '$2 == n {print $1}')
    [ -z "$ids" ] && echo "gone     $what $name"
    for id in $ids; do
      if [ "$MODE" = --delete ] && gcloud "$@" delete "$id" $P --quiet >/dev/null 2>&1; then echo "deleted  $what $name"
      else echo "exists   $what $name"; LEFT=$((LEFT + 1)); fi
    done
  done <<< "$(printf '%s' "$names" | tr '|' '\n')"
}

echo "Project $PROJECT_ID"
named "alert policy"  "$POLICIES"  monitoring policies
named "uptime check"  "$CHECKS"    monitoring uptime
named "dashboard"     "$DASHBOARD" monitoring dashboards
named "email channel" "$CHANNEL"   beta monitoring channels
item "metric $METRIC" gcloud logging metrics describe "$METRIC" $P -- gcloud logging metrics delete "$METRIC" $P --quiet
for s in $SINKS; do item "sink $s" gcloud logging sinks describe "$s" $P -- gcloud logging sinks delete "$s" $P --quiet; done
item "dataset $DATASET" bq --project_id="$PROJECT_ID" show "$PROJECT_ID:$DATASET" -- bq --project_id="$PROJECT_ID" rm -r -f -d "$PROJECT_ID:$DATASET"
item "bucket $BUCKET" gcloud storage buckets describe "gs://$BUCKET" $P -- gcloud storage rm -r "gs://$BUCKET" $P --quiet
item "load balancer (service cafe-app)" kubectl --context="gke_${PROJECT_ID}_${REGION}_$CLUSTER" get service cafe-app -- kubectl --context="gke_${PROJECT_ID}_${REGION}_$CLUSTER" delete service cafe-app
item "cluster $CLUSTER (about 5 minutes)" gcloud container clusters describe "$CLUSTER" $P --region="$REGION" -- gcloud container clusters delete "$CLUSTER" $P --region="$REGION" --quiet
item "image repository $REPO" gcloud artifacts repositories describe "$REPO" $P --location="$REGION" -- gcloud artifacts repositories delete "$REPO" $P --location="$REGION" --quiet
echo "$LEFT left"
[ "$MODE" != --delete ] || [ "$LEFT" -eq 0 ]
