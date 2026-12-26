# Phase 04 — AWS Infrastructure Provisioning

## 04.03 — EC2 and Security Group Provisioning

**Date:** 2026-12-26  
**Status:** Completed

### 1. Objective

Provision a dedicated Jenkins EC2 instance using Terraform, configure network access and AWS permissions, and attach the existing persistent EBS volume.

### 2. Terraform Implementation

Updated the Compute root module with the following files:

| File | Purpose |
|---|---|
| `security.tf` | Dedicated Security Group and network rules |
| `iam.tf` | IAM Role, ECR permission policy, and Instance Profile |
| `compute.tf` | Jenkins EC2 instance configuration |
| `attachment.tf` | Persistent EBS volume attachment |
| `data.tf` | Additional ECR repository data source |
| `variables.tf` | Compute and network input variables |
| `outputs.tf` | Provisioned infrastructure information |

### 3. Security Group

Created a dedicated Security Group named `bdduong-lacdau-jenkins-sg`.

Configured the following network rules:

| Direction | Protocol | Port | Source / Destination |
|---|---|---|---|
| Inbound | TCP | 22 | Management EC2 private IP (/32) |
| Inbound | TCP | 22 | Administrator public IP (/32) |
| Outbound | All | All | 0.0.0.0/0 |

The Security Group is managed independently from the existing Management EC2 Security Group.

Jenkins UI and inbound agent ports are not exposed to the Internet.

### 4. IAM Configuration

Created the following IAM resources:

- Role: `bdduong-lacdau-jenkins-role`
- Inline policy: `bdduong-lacdau-ecr-policy`
- Instance Profile: `bdduong-lacdau-jenkins-profile`

Configured EC2 as the trusted service.

Granted ECR authorization and image push/pull permissions, with repository-level actions restricted to the existing `do2606/bdduong` repository.

No static AWS access keys or administrator permissions were assigned to Jenkins.

### 5. EC2 Configuration

| Property | Value |
|---|---|
| Name | bdduong-lacdau-jenkins |
| Instance Type | t3.medium |
| CPU | 2 vCPU |
| Memory | 4 GiB |
| Operating System | Amazon Linux 2023 |
| AMI | ami-001b68c0b9253f201 |
| Availability Zone | ap-southeast-1b |
| Root Volume | 30 GiB, gp3, encrypted |
| Root DeleteOnTermination | true |
| Public IPv4 | Enabled |
| CPU Credit Mode | Standard |
| Instance Metadata | IMDSv2 required |
| Metadata Hop Limit | 2 |

Reused the existing default VPC, subnet, SSH key pair, and ECR repository.

### 6. Persistent EBS Attachment

Attached the existing Jenkins data volume using `aws_volume_attachment`.

| Property | Value |
|---|---|
| Volume ID | vol-0e448bebc8dcef6ba |
| Capacity | 20 GiB |
| Volume Type | gp3 |
| Requested Device | /dev/sdf |
| Detected Linux Device | /dev/nvme1n1 |
| Attachment State | attached |
| Volume State | in-use |
| DeleteOnTermination | false |

The persistent volume remains managed by the independent Storage root module.

No filesystem creation or mounting was performed during this task.

### 7. Terraform Execution

Validated the configuration incrementally:

- Security Group: 4 resources.
- Security Group and IAM: 7 resources.
- EC2 configuration: 8 resources.
- Complete Compute configuration: 9 resources.

Generated and applied a saved execution plan:

```bash
terraform validate
terraform plan -out=compute.tfplan
terraform apply compute.tfplan
```

Execution result:

```text
Apply complete! Resources: 9 added, 0 changed, 0 destroyed.
```

Verified Terraform State containing 9 managed resources and 6 data sources.

A subsequent Terraform plan reported no infrastructure changes.

### 8. Infrastructure Validation

| Validation | Result |
|---|---|
| Terraform Apply | Passed |
| Terraform State | Passed |
| Post-apply Terraform Plan | No changes |
| EBS Attachment | Passed |
| Persistent Volume DeleteOnTermination | false |
| Direct SSH from Laptop | Passed |
| SSH Network Access from Management | Passed |
| SSH Authentication from Management | Failed |
| Operating System | Verified |
| CPU and Memory | Verified |
| Root Filesystem | Verified |
| Persistent Block Device | Detected |
| IAM Role Identity | Passed |
| ECR Authorization Token | Passed |

Verified the EC2 IAM identity using:

```bash
aws sts get-caller-identity
```

Verified ECR authorization without exposing the authorization token:

```bash
aws ecr get-login-password \
  --region ap-southeast-1 > /dev/null \
  && echo "ECR authorization: OK"
```

Result:

```text
ECR authorization: OK
```

### 9. Outstanding Items and Limitations

- SSH authentication from Management EC2 failed because the connection did not provide an accepted private key.
- Direct SSH access from the administrator laptop is functional.
- ECR image push/pull operations have not yet been tested.
- Docker Agent access to EC2 instance credentials has not yet been validated.
- Terraform State backup and provider lock file commits remain pending.
- The persistent EBS volume has not yet been formatted or mounted.
- Docker and Jenkins have not yet been installed.
- Infrastructure operates within a single Availability Zone.

### 10. Outcome

Successfully provisioned and validated the dedicated Jenkins EC2 infrastructure using Terraform.

The infrastructure is ready for persistent filesystem configuration and automated Jenkins bootstrap.