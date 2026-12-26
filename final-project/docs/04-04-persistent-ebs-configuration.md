# Phase 04 — AWS Infrastructure Provisioning

## 04.04 — Persistent EBS Configuration

**Date:** 2026-12-26  
**Status:** Completed

### 1. Objective

Configure persistent storage for Jenkins Home and automate storage initialization, mounting, and validation through a reusable Bash script.

### 2. Implementation

Created `scripts/setup-jenkins-storage.sh` with the following functionality:

- EBS block device discovery using Volume ID and persistent device symlinks.
- Device availability waiting with a bounded retry loop.
- Root disk protection and block device safety checks.
- Explicit filesystem initialization using the `--initialize` argument.
- Preservation of existing ext4 filesystems.
- Persistent mount configuration using filesystem UUID.
- Existing mount and fstab conflict detection.
- Jenkins Home directory initialization.
- Filesystem and mount validation.

### 3. Storage Configuration

| Property | Value |
|---|---|
| EBS Volume ID | vol-0e448bebc8dcef6ba |
| Volume Capacity | 20 GiB |
| Volume Type | gp3 |
| Detected Device | /dev/nvme1n1 |
| Filesystem | ext4 |
| Filesystem Label | jenkins-data |
| Filesystem UUID | a7133a93-2b73-46fd-b9c8-f652dc8896a2 |
| Mount Point | /mnt/jenkins-data |
| Jenkins Home | /mnt/jenkins-data/jenkins_home |
| Ownership | 1000:1000 |
| Permissions | 0750 |

Configured the following persistent mount entry in `/etc/fstab`:

```text
UUID=a7133a93-2b73-46fd-b9c8-f652dc8896a2 /mnt/jenkins-data ext4 defaults,nofail 0 2
```

### 4. Script Execution

Initial filesystem creation:

```bash
sudo ./scripts/setup-jenkins-storage.sh \
    vol-0e448bebc8dcef6ba \
    --initialize
```

Subsequent configuration and validation:

```bash
sudo ./scripts/setup-jenkins-storage.sh \
    vol-0e448bebc8dcef6ba
```

Verified that subsequent executions preserved the existing filesystem UUID and did not create duplicate fstab entries.

### 5. Validation Results

| Test Case | Result |
|---|---|
| Device discovery by Volume ID | Passed |
| Device safety checks | Passed |
| Explicit initialization guard | Passed |
| Filesystem creation | Passed |
| Filesystem idempotency | Passed |
| Persistent mount configuration | Passed |
| Jenkins Home ownership and permissions | Passed |
| Test data readability | Passed |
| Full script idempotency | Passed |
| Automatic mount after reboot | Passed |

Created a temporary persistence test file inside Jenkins Home.

Rebooted the EC2 instance and verified:

- Automatic EBS mounting without executing the storage script.
- Preservation of test data.
- Preservation of directory ownership and permissions.
- Exactly one fstab entry for the persistent mount point.

Verified matching SHA-256 checksums for `/etc/fstab` and the test file before and after a subsequent script execution.

### 6. Limitations

- Device discovery targets Nitro-based EC2 instances using NVMe EBS devices.
- Filesystem initialization requires explicit authorization.
- Absence of filesystem signatures does not guarantee that a device contains no valuable data.
- The script backs up fstab but does not implement automatic rollback.
- Persistence across complete EC2 replacement has not yet been tested.
- EBS persistence does not replace independent data backups.
- Jenkins startup protection against a missing EBS mount will be implemented during automated bootstrap.

### 7. Outcome

Successfully configured persistent EBS storage for Jenkins Home.

The storage configuration is reusable, preserves existing filesystem data, and supports automatic mounting after system reboot.

The infrastructure is ready for automated Jenkins bootstrap.