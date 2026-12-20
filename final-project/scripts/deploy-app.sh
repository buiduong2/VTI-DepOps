#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_command kubectl
require_command helm
require_context

APP="${1:-}"

case "$APP" in
  auth|backend|dashboard)
    ;;
  *)
    fail "Usage: $0 {auth|backend|dashboard}"
    ;;
esac

require_file "charts/web-app/Chart.yaml"
require_file "values/local/$APP.yaml"

log "Deploying application: $APP"

helm upgrade --install "$APP" \
  "$ROOT_DIR/charts/web-app" \
  --namespace "$NAMESPACE" \
  --values "$ROOT_DIR/values/local/$APP.yaml" \
  --wait \
  --timeout 5m

log "Application deployment completed: $APP"

kubectl get deployment,service,pods \
  --namespace "$NAMESPACE" \
  -l "app.kubernetes.io/instance=$APP"
