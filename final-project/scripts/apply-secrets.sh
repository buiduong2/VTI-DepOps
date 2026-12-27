#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

configure_environment "${1:-local}"

require_command kubectl
require_context

# Validate all required files before applying any secret.
require_file "envs/$ENVIRONMENT/db.env"
require_file "envs/$ENVIRONMENT/auth.env"
require_file "envs/$ENVIRONMENT/backend.env"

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

apply_secret postgres-secret "envs/$ENVIRONMENT/db.env"
apply_secret auth-secret "envs/$ENVIRONMENT/auth.env"
apply_secret backend-secret "envs/$ENVIRONMENT/backend.env"

log "Secrets applied successfully"
