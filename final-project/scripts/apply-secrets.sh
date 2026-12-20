#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_command kubectl
require_context

require_file "envs/local/db.env"

log "Applying PostgreSQL Secret"

kubectl create secret generic postgres-secret \
  --namespace "$NAMESPACE" \
  --from-env-file="$ROOT_DIR/envs/local/db.env" \
  --dry-run=client -o yaml |
  kubectl apply -f -
