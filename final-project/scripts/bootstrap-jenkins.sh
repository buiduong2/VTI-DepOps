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


# Main execution
main() {
    parse_arguments "$@"

    log "Starting Jenkins bootstrap"
    log "Project directory: $PROJECT_DIR"
    log "Installation directory: $INSTALL_DIR"
    log "EBS volume: $VOLUME_ID"
    log "Initialize storage: $INITIALIZE"

    preflight_checks

    log "Bootstrap foundation validation completed"
}

main "$@"