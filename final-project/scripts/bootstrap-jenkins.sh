#!/usr/bin/env bash

set -euo pipefail

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd -P)"

JENKINS_SOURCE_DIR="${PROJECT_DIR}/jenkins"
INSTALL_DIR="/opt/lacdau/jenkins"

MOUNT_POINT="/mnt/jenkins-data"
JENKINS_HOME="${MOUNT_POINT}/jenkins_home"

SERVICE_NAME="lacdau-jenkins.service"

HOST_USER="ec2-user"

COMPOSE_VERSION="v2.24.7"
COMPOSE_PLUGIN_PATH="/usr/local/lib/docker/cli-plugins/docker-compose"

DOCKER_CLI_IMAGE="docker:25-cli"

VOLUME_ID=""
INITIALIZE=false

DOCKER_GID=""

STORAGE_UUID=""

# Logging
log() {
    printf '[BOOTSTRAP] %s\n' "$*"
}

die() {
    printf '[ERROR] %s\n' "$*" >&2
    exit 1
}


# Input parameters
usage() {
    echo "Usage: $0 <ebs-volume-id> [--initialize]"
}

parse_arguments() {
    if [[ $# -lt 1 || $# -gt 2 ]]; then
        usage
        exit 1
    fi

    VOLUME_ID="$1"

    [[ "$VOLUME_ID" =~ ^vol-[0-9a-f]+$ ]] \
        || die "Invalid EBS volume ID"

    if [[ $# -eq 2 ]]; then
        [[ "$2" == "--initialize" ]] \
            || die "Unknown argument: $2"

        INITIALIZE=true
    fi
}


# Environment validation
preflight_checks() {
    log "Running preflight checks"

    [[ "$EUID" -eq 0 ]] \
        || die "Run this script as root"

    [[ -f /etc/os-release ]] \
        || die "Unable to identify operating system"

    source /etc/os-release

    [[ "$ID" == "amzn" && "$VERSION_ID" == "2023" ]] \
        || die "Amazon Linux 2023 is required"

    [[ "$(uname -m)" == "x86_64" ]] \
        || die "Only x86_64 architecture is supported"

    id "$HOST_USER" > /dev/null 2>&1 \
        || die "Host user does not exist: $HOST_USER"

    local required_files=(
        "$SCRIPT_DIR/setup-jenkins-storage.sh"
        "$SCRIPT_DIR/validate-jenkins-storage.sh"
        "$JENKINS_SOURCE_DIR/compose.yaml"
        "$JENKINS_SOURCE_DIR/compose.aws.yaml"
        "$JENKINS_SOURCE_DIR/controller/Dockerfile"
        "$JENKINS_SOURCE_DIR/controller/plugins.txt"
        "$JENKINS_SOURCE_DIR/agents/frontend.Dockerfile"
        "$JENKINS_SOURCE_DIR/agents/java.Dockerfile"
        "$JENKINS_SOURCE_DIR/agents/deployment.Dockerfile"
        "$JENKINS_SOURCE_DIR/systemd/lacdau-jenkins.service.template"
    )

    local file

    for file in "${required_files[@]}"; do
        [[ -f "$file" ]] \
            || die "Required file not found: $file"
    done

    if systemctl is-active --quiet "$SERVICE_NAME"; then
        die "Stop Jenkins service before running bootstrap"
    fi

    log "Operating system: $PRETTY_NAME"
    log "Architecture: $(uname -m)"
    log "Host user: $HOST_USER"
    log "Preflight checks passed"
}

install_dependencies() {
    log "Checking required system utilities"

    local required_commands=(
        git curl tar gzip
        awk sed grep
        sha256sum
        lsblk blkid wipefs mkfs.ext4
        mountpoint findmnt setpriv
        systemctl
    )

    local cmd

    for cmd in "${required_commands[@]}"; do
        command -v "$cmd" > /dev/null 2>&1 \
            || die "Required command not found: $cmd"
    done

    log "Required system utilities are available"
}

install_docker() {
    log "Preparing Docker Engine"

    if ! rpm -q docker > /dev/null 2>&1; then
        log "Installing Docker Engine"

        dnf install -y docker
    else
        log "Docker Engine is already installed"
    fi

    systemctl enable --now docker.service

    systemctl is-active --quiet docker.service \
        || die "Docker service is not active"

    docker info > /dev/null \
        || die "Unable to communicate with Docker daemon"

    local server_version

    server_version="$(docker version --format '{{.Server.Version}}')"

    [[ "$server_version" == 25.* ]] \
        || die "Unsupported Docker Engine version: $server_version"

    log "Docker Engine version: $server_version"
    log "Docker Engine is ready"
}

ensure_jenkins_stopped() {
    log "Checking Jenkins runtime state"

    if systemctl is-active --quiet "$SERVICE_NAME"; then
        die "Stop Jenkins service before running bootstrap"
    fi

    local running_containers

    running_containers="$(
        docker ps -q \
            --filter "label=com.docker.compose.project=lacdau-jenkins"
    )"

    [[ -z "$running_containers" ]] \
        || die "Jenkins Compose containers are still running"

    log "Jenkins is stopped"
}

install_compose() {
    log "Preparing Docker Compose"

    local installed_version=""

    if [[ -x "$COMPOSE_PLUGIN_PATH" ]]; then
        installed_version="$(
            "$COMPOSE_PLUGIN_PATH" version --short
        )"
    fi

    if [[ "${installed_version#v}" == "${COMPOSE_VERSION#v}" ]]; then
        log "Docker Compose $COMPOSE_VERSION is already installed"
    else
        log "Installing Docker Compose $COMPOSE_VERSION"

        local asset
        local release_url
        local tmp_dir

        asset="docker-compose-linux-$(uname -m)"

        release_url="https://github.com/docker/compose/releases/download/${COMPOSE_VERSION}"

        tmp_dir="$(mktemp -d)"

        (
            trap 'rm -rf "$tmp_dir"' EXIT

            cd "$tmp_dir"

            curl -fL --retry 3 \
                "${release_url}/${asset}" \
                -o "$asset"

            curl -fL --retry 3 \
                "${release_url}/${asset}.sha256" \
                -o "${asset}.sha256"

            local expected_checksum

            expected_checksum="$(
                awk '{print $1}' "${asset}.sha256"
            )"

            printf '%s  %s\n' \
                "$expected_checksum" "$asset" \
                | sha256sum -c -

            install -D -m 0755 \
                "$asset" \
                "$COMPOSE_PLUGIN_PATH"
        )
    fi

    local actual_version

    actual_version="$(docker compose version --short)"

    [[ "${actual_version#v}" == "${COMPOSE_VERSION#v}" ]] \
        || die "Unexpected Docker Compose version: $actual_version"

    log "Docker Compose version: $actual_version"

    docker buildx version

    log "Docker Compose is ready"
}

configure_docker() {
    log "Configuring Docker permissions"

    getent group docker > /dev/null \
        || die "Docker group does not exist"

    if id -nG "$HOST_USER" \
        | tr ' ' '\n' \
        | grep -Fx docker > /dev/null; then

        log "$HOST_USER already belongs to the Docker group"
    else
        usermod -aG docker "$HOST_USER"

        log "Added $HOST_USER to the Docker group"
        log "A new login session is required for the user"
    fi

    [[ -S /var/run/docker.sock ]] \
        || die "Docker socket does not exist"

    DOCKER_GID="$(stat -c '%g' /var/run/docker.sock)"

    [[ "$DOCKER_GID" =~ ^[0-9]+$ ]] \
        || die "Invalid Docker socket GID"

    log "Docker socket GID: $DOCKER_GID"

    runuser -u "$HOST_USER" -- docker info > /dev/null \
        || die "$HOST_USER cannot access Docker"

    local user_compose_version

    user_compose_version="$(
        runuser -u "$HOST_USER" -- docker compose version --short
    )"

    [[ "${user_compose_version#v}" == "${COMPOSE_VERSION#v}" ]] \
        || die "Unexpected Compose version for $HOST_USER"

    log "Docker permissions configured successfully"
}

prepare_storage() {
    log "Preparing Jenkins persistent storage"

    local storage_args=("$VOLUME_ID")

    if [[ "$INITIALIZE" == "true" ]]; then
        storage_args+=("--initialize")
    fi

    bash "$SCRIPT_DIR/setup-jenkins-storage.sh" \
        "${storage_args[@]}"

    local volume_serial
    local device_link

    volume_serial="${VOLUME_ID/-/}"

    device_link="/dev/disk/by-id/nvme-Amazon_Elastic_Block_Store_${volume_serial}"

    [[ -b "$device_link" ]] \
        || die "EBS block device not found"

    STORAGE_UUID="$(blkid -s UUID -o value "$device_link")"

    [[ -n "$STORAGE_UUID" ]] \
        || die "Unable to determine storage UUID"

    bash "$SCRIPT_DIR/validate-jenkins-storage.sh" \
        "$STORAGE_UUID"

    log "Storage UUID: $STORAGE_UUID"
    log "Jenkins Home: $JENKINS_HOME"
    log "Persistent storage is ready"
}

build_images() {
    log "Building Jenkins Controller image"

    docker build \
        -t lacdau-jenkins-controller:local \
        "$JENKINS_SOURCE_DIR/controller"

    log "Building Frontend Agent image"

    docker build \
        --build-arg DOCKER_GID="$DOCKER_GID" \
        --build-arg DOCKER_CLI_IMAGE="$DOCKER_CLI_IMAGE" \
        -f "$JENKINS_SOURCE_DIR/agents/frontend.Dockerfile" \
        -t lacdau-jenkins-frontend:local \
        "$JENKINS_SOURCE_DIR/agents"

    log "Building Java Agent image"

    docker build \
        --build-arg DOCKER_GID="$DOCKER_GID" \
        --build-arg DOCKER_CLI_IMAGE="$DOCKER_CLI_IMAGE" \
        -f "$JENKINS_SOURCE_DIR/agents/java.Dockerfile" \
        -t lacdau-jenkins-java:local \
        "$JENKINS_SOURCE_DIR/agents"

    log "Building Deployment Agent image"

    docker build \
        -f "$JENKINS_SOURCE_DIR/agents/deployment.Dockerfile" \
        -t lacdau-jenkins-deployment:local \
        "$JENKINS_SOURCE_DIR/agents"

    log "Verifying required Jenkins images"

    local images=(
        "lacdau-jenkins-controller:local"
        "lacdau-jenkins-frontend:local"
        "lacdau-jenkins-java:local"
        "lacdau-jenkins-deployment:local"
    )

    local image

    for image in "${images[@]}"; do
        docker image inspect "$image" > /dev/null \
            || die "Required image not found: $image"

        log "Image available: $image"
    done

    log "Jenkins images prepared successfully"
}

# Main execution
main() {
    parse_arguments "$@"

    log "Starting Jenkins bootstrap"
    log "Project directory: $PROJECT_DIR"
    log "Installation directory: $INSTALL_DIR"
    log "EBS volume: $VOLUME_ID"
    log "Initialize storage: $INITIALIZE"

    preflight_checks

    install_dependencies

    install_docker

    ensure_jenkins_stopped

    install_compose

    configure_docker

    prepare_storage

    build_images

    log "Storage and image preparation completed"
}

main "$@"