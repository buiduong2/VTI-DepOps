#!/usr/bin/env bash

set -euo pipefail

EXPECTED_UUID="${1:?Usage: $0 <filesystem-uuid>}"

MOUNT_POINT="/mnt/jenkins-data"
JENKINS_HOME="${MOUNT_POINT}/jenkins_home"

JENKINS_UID=1000
JENKINS_GID=1000

die() {
    echo "ERROR: $*" >&2
    exit 1
}

echo "Validating Jenkins persistent storage"

# Validate mount point
mountpoint -q "$MOUNT_POINT" \
    || die "$MOUNT_POINT is not mounted"

# Validate filesystem identity
ACTUAL_UUID="$(findmnt -n -o UUID --mountpoint "$MOUNT_POINT")"

[[ "$ACTUAL_UUID" == "$EXPECTED_UUID" ]] \
    || die "Filesystem UUID mismatch: $ACTUAL_UUID"

# Validate filesystem type
FS_TYPE="$(findmnt -n -o FSTYPE --mountpoint "$MOUNT_POINT")"

[[ "$FS_TYPE" == "ext4" ]] \
    || die "Unexpected filesystem type: $FS_TYPE"

# Validate mount options
MOUNT_OPTIONS="$(findmnt -n -o OPTIONS --mountpoint "$MOUNT_POINT")"

[[ ",${MOUNT_OPTIONS}," == *,rw,* ]] \
    || die "Filesystem is not mounted read-write"

# Validate Jenkins Home
[[ -d "$JENKINS_HOME" ]] \
    || die "Jenkins Home does not exist"

[[ ! -L "$JENKINS_HOME" ]] \
    || die "Jenkins Home must not be a symbolic link"

# Validate the filesystem containing Jenkins Home
HOME_MOUNT="$(findmnt -n -o TARGET -T "$JENKINS_HOME")"

[[ "$HOME_MOUNT" == "$MOUNT_POINT" ]] \
    || die "Jenkins Home is on an unexpected mount"

# Validate ownership
ACTUAL_OWNER="$(stat -c '%u:%g' "$JENKINS_HOME")"

[[ "$ACTUAL_OWNER" == "${JENKINS_UID}:${JENKINS_GID}" ]] \
    || die "Unexpected Jenkins Home ownership: $ACTUAL_OWNER"

# Validate access as the Jenkins container user
setpriv \
    --reuid="$JENKINS_UID" \
    --regid="$JENKINS_GID" \
    --clear-groups \
    sh -c 'test -w "$1" && test -x "$1"' sh "$JENKINS_HOME" \
    || die "Jenkins Home is not writable or accessible by Jenkins"

echo "Mount point: $MOUNT_POINT"
echo "Filesystem UUID: $ACTUAL_UUID"
echo "Filesystem type: $FS_TYPE"
echo "Mount options: $MOUNT_OPTIONS"
echo "Jenkins Home: $JENKINS_HOME"
echo "Ownership: $ACTUAL_OWNER"

echo "Jenkins storage validation: PASSED"