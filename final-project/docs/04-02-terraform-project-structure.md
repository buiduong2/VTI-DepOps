# Phase 04 — AWS Infrastructure Provisioning

## 04.02 — Terraform Project Structure

**Date:** 2026-12-26  
**Status:** Implementation and validation completed

### 1. Objective

Establish the Terraform project structure and separate the lifecycle of Jenkins compute resources from persistent storage.

### 2. Project Structure

Created two independent Terraform root modules:

- `terraform/storage`: manages the persistent Jenkins EBS volume.
- `terraform/compute`: manages Jenkins EC2 infrastructure and volume attachment.

Each root module uses an independent local Terraform state.

Configured `.gitignore` to exclude Terraform working directories, state files, variable values, saved execution plans, and local overrides.

Both root modules were initialized successfully using AWS Provider v6.75.0.

### 3. Persistent Storage Provisioning

Implemented and provisioned `aws_ebs_volume.jenkins_data`.

| Property | Value |
|---|---|
| Name | bdduong-lacdau-jenkins-data |
| Region | ap-southeast-1 |
| Availability Zone | ap-southeast-1b |
| Volume Type | gp3 |
| Capacity | 20 GiB |
| IOPS | 3000 |
| Throughput | 125 MiB/s |
| Encryption | Enabled (aws/ebs) |
| Lifecycle Protection | prevent_destroy |
| Volume State | Available |

Created the volume using a saved Terraform execution plan.

Provisioning completed successfully in 11 seconds.

Verified the resource through Terraform State, AWS CLI, and AWS Management Console.

A subsequent Terraform plan reported no infrastructure changes.

### 4. Compute Root Module Initialization

Implemented the initial provider configuration, input variables, data sources, and infrastructure context output.

Configured data sources to discover:

- Existing persistent EBS volume.
- Default VPC.
- Default subnet in the EBS Availability Zone.
- Amazon Linux 2023 AMI.
- Existing EC2 SSH key pair.

Passed the EBS volume ID from Storage to Compute using an environment variable:

```bash
export TF_VAR_jenkins_data_volume_id="$(terraform -chdir=../storage output -raw volume_id)"
```

The Compute module derives the target subnet from the existing EBS Availability Zone, avoiding duplicated AZ configuration.

### 5. AMI Lookup Issue

The initial AMI lookup failed because the AMI used by the Management EC2 instance had been deprecated.

Investigated the issue using AWS CLI and replaced the deprecated AMI with an available Amazon Linux 2023 x86_64 AMI.

Retained a fixed AMI ID to prevent unexpected EC2 replacement when newer AMIs become available.

Verified RunInstances permissions for the replacement AMI and t3.medium instance type using AWS dry-run.

The subsequent Terraform plan successfully resolved all five data sources.

### 6. Validation Results

| Validation | Result |
|---|---|
| Terraform initialization | Passed |
| Configuration validation | Passed |
| State exclusion from Git | Passed |
| Persistent EBS provisioning | Passed |
| Storage configuration consistency | Passed |
| Cross-root input transfer | Passed |
| Automatic subnet selection | Passed |
| AMI lookup | Passed after correction |
| EC2 RunInstances dry-run | Passed |

### 7. Outstanding Items and Limitations

- Terraform state is stored locally on the Management EC2 instance.
- External state backup has not yet been implemented.
- Provider lock files still need to be committed.
- The persistent EBS volume has not been attached, formatted, or mounted.
- Compute resources have not yet been provisioned.
- RunInstances dry-run validates permissions for the tested request but does not guarantee successful provisioning.
- The infrastructure currently targets a single Availability Zone.

### 8. Outcome

Successfully established independent Storage and Compute root modules, provisioned persistent Jenkins storage, and validated discovery of existing AWS infrastructure.

The project is ready for EC2, Security Group, IAM, and volume attachment implementation in the next stage.