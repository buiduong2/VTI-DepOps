#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_command kubectl
require_context

apply_secret() {
  local secret_name="$1"
  local env_file="$2"

  require_file "$env_file"

  log "Applying secret: $secret_name"

  kubectl create secret generic "$secret_name" \
    --namespace "$NAMESPACE" \
    --from-env-file="$ROOT_DIR/$env_file" \
    --dry-run=client \
    -o yaml |
    kubectl apply -f -
}

apply_secret postgres-secret envs/local/db.env
apply_secret auth-secret envs/local/auth.env
apply_secret backend-secret envs/local/backend.env

log "Secrets applied successfully"