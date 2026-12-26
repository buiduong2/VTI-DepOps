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

# Validate block device safety
ROOT_SOURCE="$(findmnt -n -o SOURCE /)"
ROOT_DISK="$(lsblk -ndo PKNAME "$ROOT_SOURCE")"

[[ -n "$ROOT_DISK" ]] \
    || die "Unable to identify root disk"

[[ "$DEVICE" != "/dev/$ROOT_DISK" ]] \
    || die "Refusing to operate on root disk"

[[ "$(lsblk -ndo TYPE "$DEVICE")" == "disk" ]] \
    || die "Expected a whole disk"

[[ "$(lsblk -nr -o TYPE "$DEVICE" | wc -l)" -eq 1 ]] \
    || die "Device contains partitions or dependent devices"

[[ "$(lsblk -ndo SERIAL "$DEVICE")" == "$VOLUME_SERIAL" ]] \
    || die "EBS volume serial mismatch"

echo "Root disk: /dev/$ROOT_DISK"
echo "Device safety checks: OK"


# Initialize filesystem if explicitly allowed
FS_TYPE="$(lsblk -ndo FSTYPE "$DEVICE")"

if [[ "$FS_TYPE" == "ext4" ]]; then
    echo "Existing ext4 filesystem detected"

elif [[ -n "$FS_TYPE" ]]; then
    die "Unsupported filesystem: $FS_TYPE"

else
    SIGNATURES="$(wipefs -n --noheadings "$DEVICE")"

    [[ -z "$SIGNATURES" ]] \
        || die "Existing disk signatures detected"

    if findmnt -rn -S "$DEVICE" > /dev/null; then
        die "Device is already mounted"
    fi

    [[ "${2:-}" == "--initialize" ]] \
        || die "No filesystem found. Explicit --initialize required"

    echo "Initializing ext4 filesystem on $DEVICE"

    mkfs.ext4 -L jenkins-data "$DEVICE"
fi

FS_UUID="$(blkid -s UUID -o value "$DEVICE")"

[[ -n "$FS_UUID" ]] \
    || die "Unable to determine filesystem UUID"

echo "Filesystem UUID: $FS_UUID"


# Configure persistent mount

FSTAB_ENTRY="UUID=$FS_UUID $MOUNT_POINT ext4 defaults,nofail 0 2"

mkdir -p "$MOUNT_POINT"

if mountpoint -q "$MOUNT_POINT"; then
    CURRENT_UUID="$(findmnt -n -o UUID --mountpoint "$MOUNT_POINT")"

    [[ "$CURRENT_UUID" == "$FS_UUID" ]] \
        || die "Mount point is occupied by another filesystem"
else
    [[ -z "$(ls -A "$MOUNT_POINT")" ]] \
        || die "Mount point contains existing files"

    if findmnt -rn -S "$DEVICE" > /dev/null; then
        die "Device is mounted at another location"
    fi
fi

EXISTING_ENTRY="$(awk -v target="$MOUNT_POINT" \
    '$1 !~ /^#/ && $2 == target' /etc/fstab)"

if [[ -z "$EXISTING_ENTRY" ]]; then
    cp -a /etc/fstab "/etc/fstab.bak.$(date +%s)"

    printf '\n%s\n' "$FSTAB_ENTRY" >> /etc/fstab

    echo "Added persistent mount configuration"

elif [[ "$EXISTING_ENTRY" == "$FSTAB_ENTRY" ]]; then
    echo "Persistent mount configuration already exists"

else
    die "Conflicting fstab entry detected"
fi

findmnt --verify || die "Invalid fstab configuration"

systemctl daemon-reload

if ! mountpoint -q "$MOUNT_POINT"; then
    mount "$MOUNT_POINT"
fi

CURRENT_UUID="$(findmnt -n -o UUID --mountpoint "$MOUNT_POINT")"

[[ "$CURRENT_UUID" == "$FS_UUID" ]] \
    || die "Mounted filesystem UUID mismatch"

echo "Persistent EBS mounted successfully"


# Initialize Jenkins data directory

mkdir -p "$JENKINS_HOME"

chown 1000:1000 "$JENKINS_HOME"

chmod 0750 "$JENKINS_HOME"

echo "Jenkins Home: $JENKINS_HOME"
echo "Storage configuration completed successfully"

df -hT "$MOUNT_POINT"