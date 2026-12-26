# Phase 04 — AWS Infrastructure Provisioning

## 04.02 — EBS Persistence Lab

**Date:** 2026-12-26  
**Status:** Completed

### 1. Objective

Validate the EBS volume lifecycle and Linux filesystem management before implementing persistent storage for the Jenkins infrastructure using Terraform.

### 2. Lab Environment

| Component | Configuration |
|---|---|
| EC2 Instance | bdduong-bastion |
| Operating System | Amazon Linux 2023 |
| Availability Zone | ap-southeast-1b |
| Root Volume | 20 GiB, XFS |
| Lab Volume | bdduong-ebs-lab |
| Volume Type | gp3 |
| Volume Size | 1 GiB |
| Encryption | AWS-managed KMS key (aws/ebs) |
| Filesystem | ext4 |
| Mount Point | /mnt/ebs-lab |

### 3. Implementation

#### 3.1. Volume Creation and Attachment

- Inspected the existing root volume, partitions, filesystems, and mount points.
- Created an encrypted EBS volume using the AWS Management Console.
- Attached the volume to the existing Management EC2 instance.
- Verified that Linux detected the new block device as `/dev/xvdf`.

#### 3.2. Filesystem Initialization

Verified that the new volume contained no recognized filesystem signatures.

```bash
sudo wipefs -n /dev/xvdf
sudo file -s /dev/xvdf
sudo mkfs.ext4 /dev/xvdf
lsblk -f
```

Created an ext4 filesystem directly on the block device without partitioning.

#### 3.3. Mounting and Data Verification

```bash
sudo mkdir -p /mnt/ebs-lab
sudo mount /dev/xvdf /mnt/ebs-lab

echo "Hello from EBS" | sudo tee /mnt/ebs-lab/hello.txt

findmnt /mnt/ebs-lab
df -hT /mnt/ebs-lab
```

Verified that the mount point used the new EBS filesystem instead of the root filesystem.

#### 3.4. Mount Point Behavior

Created files with the same name under the mount point on both the root filesystem and the EBS filesystem.

Verified that mounting the EBS filesystem concealed the underlying root filesystem content without deleting it.

This experiment identified a potential deployment issue: Jenkins could write data to the root volume if the persistent EBS volume was not mounted before startup.

#### 3.5. Persistence Verification

- Unmounted the EBS filesystem.
- Detached the volume using the AWS Management Console.
- Verified that the block device disappeared from Linux.
- Reattached the same EBS volume.
- Verified that the filesystem UUID remained unchanged.
- Mounted the existing filesystem using its UUID without formatting it again.

```bash
sudo mount UUID=8326a101-83cc-4b9e-bd99-030d05caed27 /mnt/ebs-lab

cat /mnt/ebs-lab/hello.txt
```

Result:

```text
Hello from EBS
```

#### 3.6. Persistent Mount Configuration

Backed up `/etc/fstab` and added the following entry:

```text
UUID=8326a101-83cc-4b9e-bd99-030d05caed27 /mnt/ebs-lab ext4 defaults,nofail 0 2
```

Verified the configuration by unmounting the filesystem and executing:

```bash
sudo mount -a
```

The filesystem was successfully mounted, and the existing data remained accessible.

#### 3.7. Resource Cleanup

- Restored the original `/etc/fstab`.
- Verified the restored configuration without errors or warnings.
- Unmounted the filesystem.
- Removed temporary files and the mount point.
- Detached and deleted the lab EBS volume.
- Verified that only the original root volume remained attached.
- Removed the temporary configuration backup.

### 4. Validation Results

| Test | Result |
|---|---|
| EBS creation and attachment | Passed |
| Block device detection | Passed |
| Filesystem initialization | Passed |
| Mount and file operations | Passed |
| Mount point behavior | Passed |
| Data persistence after detach and reattach | Passed |
| UUID-based mounting | Passed |
| Mount configuration through fstab | Passed |
| Resource cleanup | Passed |

### 5. Infrastructure Design Implications

The following decisions will be applied to the Jenkins infrastructure:

- Manage persistent EBS storage independently from EC2 compute resources using separate Terraform root modules and state files.
- Provision EC2 and its persistent EBS volume within the same Availability Zone.
- Initialize the filesystem only when provisioning a verified empty volume.
- Preserve existing filesystems and data during EC2 replacement.
- Use filesystem UUIDs for persistent mount configuration.
- Verify the expected EBS filesystem is mounted before starting Jenkins.
- Store Jenkins Home on the persistent EBS volume.
- Unmount the filesystem safely before detaching the volume.

### 6. Limitations

- Persistence was verified by detaching and reattaching the volume to the same EC2 instance.
- Mount configuration was validated using `mount -a` without rebooting the instance.
- EC2 replacement, cross-instance volume attachment, and automated bootstrap were not tested in this lab.
- EBS snapshot and backup procedures were outside the scope of this experiment.

### 7. Outcome

Successfully validated the EBS lifecycle, filesystem initialization, mount behavior, data persistence, and persistent mount configuration.

All temporary resources were removed. The Management EC2 instance was restored to its original storage configuration.

The results provide the foundation for implementing persistent Jenkins storage using Terraform and automated bootstrap scripts.