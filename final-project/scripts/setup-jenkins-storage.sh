#!/usr/bin/env bash

set -euo pipefail

VOLUME_ID="${1:?Usage: $0 <ebs-volume-id>}"
MOUNT_POINT="/mnt/jenkins-data"
JENKINS_HOME="${MOUNT_POINT}/jenkins_home"

die() {
    echo "ERROR: $*" >&2
    exit 1
}

[[ "$EUID" -eq 0 ]] || die "Run this script as root"

[[ "$VOLUME_ID" =~ ^vol-[0-9a-f]+$ ]] \
    || die "Invalid EBS volume ID"

# Discover the EBS block device
VOLUME_SERIAL="${VOLUME_ID/-/}"
DEVICE_LINK="/dev/disk/by-id/nvme-Amazon_Elastic_Block_Store_${VOLUME_SERIAL}"

echo "Waiting for EBS volume: $VOLUME_ID"

for ((i = 0; i < 60; i++)); do
    if [[ -b "$DEVICE_LINK" ]]; then
        break
    fi

    sleep 2
done

[[ -b "$DEVICE_LINK" ]] \
    || die "EBS block device not found"

DEVICE="$(readlink -f "$DEVICE_LINK")"

echo "EBS volume: $VOLUME_ID"
echo "Block device: $DEVICE"
echo "Mount point: $MOUNT_POINT"
