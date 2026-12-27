#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

configure_environment "${1:-local}"

require_command kubectl
require_command helm
require_context

require_file "charts/postgresql/Chart.yaml"
require_file "values/$ENVIRONMENT/postgres.yaml"

log "Deploying PostgreSQL"

helm upgrade --install postgres \
  "$ROOT_DIR/charts/postgresql" \
  --namespace "$NAMESPACE" \
  --values "$ROOT_DIR/values/$ENVIRONMENT/postgres.yaml" \
  --wait \
  --timeout 5m

log "Checking PostgreSQL resources"

kubectl get statefulset,svc,pods,pvc \
  --namespace "$NAMESPACE"
