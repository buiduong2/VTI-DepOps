#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

IMAGE_REPOSITORY="duongbd1997/lacdau-dashboard"
CONTAINER_NAME="lacdau-runtime-dashboard-1"

validate_image_tag() {
    local tag="$1"

    if [[ ! "$tag" =~ ^homelab-[0-9]+-[0-9a-f]{7,}$ ]]; then
        echo "Invalid homelab image tag: $tag" >&2
        return 1
    fi
}

get_running_image() {
    docker inspect "$CONTAINER_NAME" \
        --format '{{.Config.Image}}'
}

pull_image() {
    local image="$1"

    echo "=== Pull Image ==="

    DASHBOARD_IMAGE="$image" docker compose pull dashboard
}

deploy_image() {
    local image="$1"

    echo "=== Update Container ==="

    DASHBOARD_IMAGE="$image" docker compose up -d \
        --no-deps \
        --pull never \
        --wait \
        --wait-timeout 60 \
        dashboard
}

smoke_test() {
    echo "=== Smoke Test ==="

    curl --fail --silent --show-error \
        --retry 10 \
        --retry-all-errors \
        --retry-delay 2 \
        --max-time 5 \
        http://localhost:5173/ > /dev/null
}

persist_version() {
    local image="$1"

    echo "=== Persist Deployment Version ==="

    sed -i "s|^DASHBOARD_IMAGE=.*|DASHBOARD_IMAGE=${image}|" .env
}

activate_version() {
    local image="$1"

    deploy_image "$image" || return 1

    smoke_test || return 1

    persist_version "$image" || return 1
}

rollback() {
    local previous_image="$1"

    echo "=== Rollback Started ==="
    echo "Restoring image: $previous_image"

    if activate_version "$previous_image"; then
        echo "=== Rollback Successful ==="
        return 0
    fi

    echo "=== Rollback Failed ===" >&2
    return 1
}

verify_previous_state() {
    local status
    local health

    status="$(docker inspect "$CONTAINER_NAME" \
        --format '{{.State.Status}}')" || return 1

    health="$(docker inspect "$CONTAINER_NAME" \
        --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}')" \
        || return 1

    if [[ "$status" != "running" || "$health" != "healthy" ]]; then
        echo "Previous container is not healthy" >&2
        return 1
    fi

    smoke_test
}
main() {
    local tag="${1:?Usage: deploy-dashboard.sh <image-tag>}"

    validate_image_tag "$tag"

    local target_image="${IMAGE_REPOSITORY}:${tag}"
    local previous_image

    echo "=== Verify Previous State ==="

    verify_previous_state

    previous_image="$(get_running_image)"

    echo "=== Deploy Dashboard ==="
    echo "Previous image: $previous_image"
    echo "Target image: $target_image"

    pull_image "$target_image"

    if activate_version "$target_image"; then
        echo "=== Deployment Successful ==="

        docker compose ps dashboard

        return 0
    fi

    echo "=== Deployment Failed ===" >&2

    if rollback "$previous_image"; then
        echo "Previous version restored successfully"
    else
        echo "Manual intervention required" >&2
    fi

    return 1
}

main "$@"