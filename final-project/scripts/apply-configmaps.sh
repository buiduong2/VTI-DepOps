#!/usr/bin/env bash

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_command kubectl
require_context

require_file "envs/local/dashboard.config.js"

log "Applying Dashboard ConfigMap"

kubectl create configmap dashboard-config \
  --namespace "$NAMESPACE" \
  --from-file=config.js="$ROOT_DIR/envs/local/dashboard.config.js" \
  --dry-run=client \
  -o yaml | kubectl apply -f -
