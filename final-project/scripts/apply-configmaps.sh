#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

configure_environment "${1:-local}"

require_command kubectl
require_context

require_file "envs/$ENVIRONMENT/dashboard.config.js"

log "Applying Dashboard ConfigMap"

kubectl create configmap dashboard-config \
  --namespace "$NAMESPACE" \
  --from-file=config.js="$ROOT_DIR/envs/$ENVIRONMENT/dashboard.config.js" \
  --dry-run=client \
  -o yaml |
  kubectl apply -f -
