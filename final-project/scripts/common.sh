#!/usr/bin/env bash

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

CLUSTER_NAME="${CLUSTER_NAME:-lacdau}"
NAMESPACE="${NAMESPACE:-lacdau}"
EXPECTED_CONTEXT="${EXPECTED_CONTEXT:-kind-$CLUSTER_NAME}"

log() {
  printf '\n==> %s\n' "$1"
}

fail() {
  echo "ERROR: $*" >&2
  exit 1
}

require_file() {
  [[ -f "$ROOT_DIR/$1" ]] ||
    fail "Missing file: $1"
}

require_command() {
  command -v "$1" >/dev/null 2>&1 ||
    fail "Command not found: $1"
}

require_context() {
  local current_context

  current_context="$(kubectl config current-context 2>/dev/null)" ||
    fail "No Kubernetes context selected"

  [[ "$current_context" == "$EXPECTED_CONTEXT" ]] ||
    fail "Expected context: $EXPECTED_CONTEXT, actual: $current_context"
}

configure_environment() {
  ENVIRONMENT="${1:-local}"

  case "$ENVIRONMENT" in
    local)
      NAMESPACE="lacdau"
      EXPECTED_CONTEXT="kind-lacdau"
      ;;
    aws)
      NAMESPACE="bdduong-ns"
      EXPECTED_CONTEXT="arn:aws:eks:ap-southeast-1:040954566426:cluster/do2606"
      ;;
    *)
      fail "Unsupported environment: $ENVIRONMENT"
      ;;
  esac
}
