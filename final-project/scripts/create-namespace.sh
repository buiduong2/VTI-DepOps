#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_command kubectl
require_context

log "Creating namespace: $NAMESPACE"

kubectl create namespace "$NAMESPACE" \
  --dry-run=client -o yaml |
  kubectl apply -f -

kubectl get namespace "$NAMESPACE"
