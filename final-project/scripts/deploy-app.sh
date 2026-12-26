#!/usr/bin/env bash
set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

require_command kubectl
require_command helm

APP="${1:-}"
ENVIRONMENT="${2:-}"
IMAGE_TAG="${3:-}"

# Validate application
case "$APP" in
  auth|backend|dashboard)
    ;;
  *)
    fail "Unsupported application: $APP"
    ;;
esac

# Configure target environment
case "$ENVIRONMENT" in
    local)
        EXPECTED_CONTEXT="kind-lacdau"
        NAMESPACE="lacdau"
        ;;
    aws)
        EXPECTED_CONTEXT="lacdau-aws"
        NAMESPACE="bdduong-ns"
        ;;
    *)
        fail "Unsupported environment: $ENVIRONMENT"
        ;;
esac

# Validate image tag
[[ "$IMAGE_TAG" =~ ^[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,127}$ ]] ||
  fail "Invalid image tag: $IMAGE_TAG"

if [[ "$ENVIRONMENT" == "aws" ]]; then
    [[ "$IMAGE_TAG" == "lacdau-${APP}-ci-"* ]] \
        || fail "Image tag does not match application: $APP"
fi

# Validate deployment configuration
require_context
require_file "charts/web-app/Chart.yaml"
require_file "values/$ENVIRONMENT/$APP.yaml"

log "Deployment configuration"

echo "Application: $APP"
echo "Environment: $ENVIRONMENT"
echo "Image tag:   $IMAGE_TAG"
echo "Context:     $EXPECTED_CONTEXT"
echo "Namespace:   $NAMESPACE"

log "Deploying application: $APP"

helm upgrade --install "$APP" \
  "$ROOT_DIR/charts/web-app" \
  --namespace "$NAMESPACE" \
  --values "$ROOT_DIR/values/$ENVIRONMENT/$APP.yaml" \
  --set-string "image.tag=$IMAGE_TAG" \
  --atomic \
  --wait \
  --timeout 5m

log "Verifying deployment rollout"

kubectl rollout status "deployment/$APP" \
  --namespace "$NAMESPACE" \
  --timeout=120s

log "Application deployment completed: $APP"

kubectl get deployment,service,pods \
  --namespace "$NAMESPACE" \
  -l "app.kubernetes.io/instance=$APP"

log "Deployed container image"

kubectl get deployment "$APP" \
  --namespace "$NAMESPACE" \
  -o jsonpath='{.spec.template.spec.containers[*].image}'

echo
