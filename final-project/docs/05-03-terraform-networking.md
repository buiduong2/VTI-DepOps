# Phase 05.03 — Terraform Networking

## 1. Objective

Provision application DNS records using Terraform while reusing the existing shared AWS networking infrastructure.

## 2. Existing Infrastructure

- AWS region: `ap-southeast-1`
- Execution role: `EC2-Terraform-Role`
- Public Hosted Zone: `do2606.click`
- Hosted Zone ID: `Z097021610IM79I6EMOY`
- Shared ALB: `k8s-albdo2606group-4aa6ba33ce`
- ALB canonical Hosted Zone ID: `Z1LMS91P8CMLE5`

The existing Hosted Zone and ALB were referenced through Terraform data sources.

No new Hosted Zone, ALB, VPC, subnet, or ACM certificate was provisioned.

## 3. Terraform Implementation

Created an independent Terraform root configuration under `terraform/networking/`.

Configuration files:

- `versions.tf`
- `providers.tf`
- `variables.tf`
- `data.tf`
- `dns.tf`
- `outputs.tf`
- `.terraform.lock.hcl`

Reused AWS Provider version `6.75.0`.

Used `for_each` to manage three application DNS records with stable resource identities.

Configured A Alias records with overwrite protection and target health evaluation enabled.

## 4. Provisioning Results

Terraform plan:

`3 to add, 0 to change, 0 to destroy`

Terraform apply:

`3 added, 0 changed, 0 destroyed`

Created records:

| Application | Domain |
|---|---|
| Auth | bdduong-lacdau-auth.do2606.click |
| Backend | bdduong-lacdau-api.do2606.click |
| Dashboard | bdduong-lacdau-dashboard.do2606.click |

All records point to the existing shared EKS ALB.

## 5. Validation

| Validation | Result |
|---|---|
| Terraform initialization | PASS |
| Terraform configuration validation | PASS |
| Existing resource discovery | PASS |
| DNS provisioning | PASS |
| Terraform state verification | PASS |
| AWS CLI record verification | PASS |
| DNS resolution | PASS |
| TLS certificate validation | PASS |
| HTTPS connectivity | PASS |
| Terraform drift detection | PASS |

All three application domains resolved to the same IPv4 address set as the shared ALB during validation.

Terraform state contains three managed DNS resources and two data sources.

A subsequent Terraform plan returned no changes with exit code 0.

## 6. Application Routing Status

All three application URLs returned HTTP 503 during HTTPS validation.

DNS resolution and TLS connectivity were successful.

Application routing and availability remain unverified because application workloads have not been deployed and the shared EKS infrastructure is unavailable.

The exact source of the HTTP 503 responses was not investigated.

## 7. Infrastructure Ownership

Terraform manages only the three application DNS records.

The existing Hosted Zone, shared ALB, listener rules, and target groups remain outside the Terraform networking resource lifecycle.

Application routing will be configured through Kubernetes Ingress and reconciled by the AWS Load Balancer Controller.

## 8. Limitations

- IAM simulation reported an explicit deny for ALB discovery, although actual AWS CLI and Terraform discovery succeeded.
- The reason for the IAM simulation discrepancy was not investigated.
- Application routing remains blocked by EKS infrastructure availability.
- Terraform networking uses an independent local state.
- State restoration has not been tested.

## 9. Status

Terraform Networking provisioning and DNS validation completed successfully.

Application deployment and end-to-end HTTPS validation remain pending.