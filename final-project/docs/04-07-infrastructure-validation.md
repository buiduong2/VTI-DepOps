# Phase 04 — AWS Infrastructure

## 04.07 Infrastructure Validation

**Status:** Completed  
**Date:** 2026-12-27

### 1. Objective

Validate the provisioned AWS infrastructure, verify Terraform state consistency, track provider dependency lockfiles, and establish an independent Terraform state backup.

### 2. Terraform State and Drift Validation

Both Terraform root modules were validated on the Management EC2 instance.

| Property | Storage | Compute |
|---|---|---|
| Terraform version | 1.16.5 | 1.16.5 |
| AWS provider | 6.75.0 | 6.75.0 |
| Managed resources | 1 | 9 |
| Data sources | 0 | 6 |
| Configuration validation | PASSED | PASSED |
| Terraform plan | No changes | No changes |
| Plan exit code | 0 | 0 |

No infrastructure changes were required.

### 3. AWS Resource Validation

AWS resources were inspected directly using AWS CLI.

#### EC2 Instance

- Instance ID: `i-0e097661d4d422140`
- Instance type: `t3.medium`
- Availability Zone: `ap-southeast-1b`
- Instance state: running
- System status: ok
- Instance status: ok
- IMDSv2 tokens: required
- Metadata response hop limit: 2
- IAM instance profile: `bdduong-lacdau-jenkins-profile`

#### Persistent EBS Volume

- Volume ID: `vol-0e448bebc8dcef6ba`
- Volume type: gp3
- Capacity: 20 GiB
- IOPS: 3000
- Throughput: 125 MiB/s
- Encryption: enabled
- Volume state: in-use
- Attachment state: attached
- DeleteOnTermination: false

The persistent Jenkins data volume is retained independently of the EC2 instance termination lifecycle.

#### Security Group

- SSH access restricted to the administrator and Management EC2.
- No inbound rule for Jenkins port 8080.
- Outbound traffic permitted.
- Jenkins UI accessed through an SSH tunnel.

#### IAM Configuration

- IAM role: `bdduong-lacdau-jenkins-role`
- Trust principal: `ec2.amazonaws.com`
- Inline policy: `bdduong-lacdau-ecr-policy`
- ECR authorization token permission enabled.
- Image push and pull permissions restricted to `do2606/bdduong`.
- No additional managed IAM policies attached.

All inspected AWS resource configurations matched the intended infrastructure design.

### 4. Terraform Dependency Lockfiles

The original dependency lockfiles were copied from Management EC2 to Homelab and committed to the infrastructure repository.

Tracked files:

- `terraform/storage/.terraform.lock.hcl`
- `terraform/compute/.terraform.lock.hcl`

Both files retained their original SHA256 checksum:

```text
6e189db9735b171d00a70610fd6822e8aac8a2f82ace9a7879185c4d793f24f0
```

An untracked-file conflict occurred during repository synchronization on Management EC2. The original files were temporarily moved outside the repository before pulling the committed versions.

File comparisons and Terraform configuration validation passed after synchronization. Temporary copies were removed.

Commit: `cba60e5`

No provider upgrades or infrastructure changes were performed.

### 5. Terraform State Backup

Terraform state was exported using `terraform state pull`.

Backup identifier:

```text
20261226T165650Z
```

Backup locations:

- Management EC2: `~/.local/share/lacdau/terraform-backup/20261226T165650Z`
- Homelab: `~/.local/share/lacdau/terraform-backup/20261226T165650Z`

Backup structure:

```text
20261226T165650Z/
├── SHA256SUMS
├── compute/
│   └── terraform.tfstate
└── storage/
    └── terraform.tfstate
```

State metadata:

| Property | Storage | Compute |
|---|---|---|
| State format version | 4 | 4 |
| Serial | 2 | 10 |
| Managed resources | 1 | 9 |
| Data sources | 0 | 6 |
| File size | 2235 bytes | 28615 bytes |

Validation results:

- State JSON parsing: PASSED
- Managed resource count: PASSED
- Management EC2 checksum verification: PASSED
- Homelab checksum verification: PASSED
- Backup directory permissions (700): PASSED
- Backup file permissions (600): PASSED
- Git exclusion verification: PASSED on Homelab

Terraform state backups are stored outside the Git repository.

### 6. Infrastructure Summary

Phase 04 established the AWS infrastructure required for application deployment and CI/CD integration.

Completed components:

- AWS environment assessment.
- Terraform-managed persistent EBS storage.
- Terraform-managed Jenkins EC2 instance.
- Restricted security group and repository-scoped IAM permissions.
- Persistent Jenkins storage configuration.
- Jenkins host bootstrap and systemd service.
- Jenkins controller and dynamic Docker agents.
- GitHub, ECR, and Kubernetes authentication.
- Three CI jobs and three CD jobs.
- Environment-aware pipeline configuration.
- Jenkins configuration persistence validation.
- Terraform dependency lockfiles and state backups.

### 7. Limitations

- Terraform uses a local state backend.
- State backups are created manually.
- Backup files do not have separate application-level encryption.
- Terraform state restoration has not been tested.
- Complete EC2 replacement and Jenkins recovery have not been tested.
- Jenkins is accessed through an SSH tunnel rather than a public HTTPS endpoint.
- AWS application image publishing and deployment have not yet been executed through the configured CI/CD jobs.
- Application deployment, ingress configuration, and end-to-end CI/CD validation remain outside this phase.

### 8. Conclusion

Phase 04 infrastructure provisioning and configuration validation are complete.

The provisioned infrastructure matches the Terraform configuration. Jenkins configuration persists across controller container recreation, and independent Terraform state backups are available on Homelab.

The infrastructure is ready for Phase 05 — Application Deployment on AWS EKS.