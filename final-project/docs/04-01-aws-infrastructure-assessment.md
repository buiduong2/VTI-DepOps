# Phase 04 — AWS Infrastructure Provisioning

## 04.01 — AWS Infrastructure Assessment

### Objective

Assess the existing AWS environment, infrastructure constraints, and permissions before provisioning the Jenkins server using Terraform.

### 1. Management Server

The existing EC2 instance will be reused as the Terraform execution host.

| Component | Configuration |
|---|---|
| Instance type | t2.small |
| Operating system | Amazon Linux 2023 |
| Region | ap-southeast-1 |
| Availability Zone | ap-southeast-1b |
| Terraform | 1.16.5 |
| AWS CLI | 2.33.15 |
| IAM Role | EC2-Terraform-Role |

AWS authentication is provided through the existing EC2 Instance Profile without static AWS credentials.

### 2. Network Assessment

The existing Default VPC and public subnet were inspected using AWS Console and AWS CLI.

| Resource | Configuration |
|---|---|
| VPC | vpc-0cf7a50ee64189777 |
| VPC CIDR | 172.31.0.0/16 |
| Subnet | subnet-0abdc6b4552b83916 |
| Subnet CIDR | 172.31.16.0/20 |
| Internet Gateway | igw-0593ea5624971faf5 |
| Default route | 0.0.0.0/0 via Internet Gateway |

The existing network satisfies the Jenkins connectivity requirements. A dedicated VPC, NAT Gateway, and VPC Peering are not required.

### 3. Instance Type Restrictions

EC2 provisioning permissions were evaluated using AWS CLI dry-run requests.

| Instance type | Result |
|---|---|
| t2.micro | Allowed |
| t2.small | Allowed |
| t2.medium | Allowed |
| t2.large | Denied |
| t3.micro | Allowed |
| t3.small | Allowed |
| t3.medium | Allowed |
| t3.large | Denied |

The t3.large request was explicitly denied by an AWS Organizations Service Control Policy.

The t3.medium instance type was selected as the proposed Jenkins host, providing 2 vCPUs and 4 GiB of RAM.

### 4. Infrastructure Permissions

| Operation | Dry-run result |
|---|---|
| RunInstances — t3.medium | Passed |
| RunInstances with existing Instance Profile | Passed |
| CreateVolume — encrypted gp3 | Passed |
| AttachVolume | Passed |
| CreateSecurityGroup | Passed |
| AuthorizeSecurityGroupIngress | Passed |

No AWS resources were created during the assessment.

### 5. EKS Assessment

| Component | Configuration |
|---|---|
| Cluster | do2606 |
| Region | ap-southeast-1 |
| Target namespace | bdduong-ns |
| API endpoint access | Public and private |
| Authentication | AWS IAM |

The existing EC2 IAM Role successfully authenticated with the Kubernetes API.

Authorization checks revealed broad cluster-level permissions, including permission to delete nodes and create cluster role bindings.

A dedicated namespace-scoped Kubernetes Service Account is proposed for Jenkins deployments instead of reusing the privileged Terraform IAM Role.

### 6. Proposed Infrastructure

| Resource | Configuration |
|---|---|
| Jenkins EC2 | t3.medium |
| Root volume | 30 GiB gp3 |
| Jenkins data volume | 20 GiB encrypted gp3 |
| Network | Existing VPC and public subnet |
| Security Group | Dedicated Terraform-managed Security Group |
| Jenkins runtime | Docker Compose |
| Build agents | Dynamic Docker agents |
| Concurrent agents | 1 |
| Deployment authentication | Dedicated Kubernetes Service Account |

The Jenkins data volume will be managed separately from the EC2 instance to support instance replacement and data persistence.

### 7. Limitations and Pending Validation

- Dry-run results confirm authorization for the tested requests, not successful resource provisioning.
- Jenkins resource consumption must be validated on the selected instance type.
- EBS attachment, mounting, persistence, and recovery require runtime testing.
- Jenkins deployment credentials and namespace-scoped permissions have not been configured.
- Resource tagging and deletion permissions remain unverified.
- Replacing the requested RDS database with PostgreSQL on EKS remains subject to instructor approval.

### Result

Infrastructure assessment completed. The existing AWS environment supports the proposed Jenkins infrastructure, subject to provisioning and runtime validation.

Proceed to Phase 04.02 — Terraform Project Structure.