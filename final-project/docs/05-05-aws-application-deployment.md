# Phase 05.05 — AWS Application Deployment

**Date:** 2026-12-31  
**Status:** Completed  
**Environment:** AWS EKS

## 1. Objective

Deploy the Lacdau Auth Server, Backend, and Dashboard to AWS EKS using the existing Jenkins CD pipelines and previously published ECR images.

Validate application readiness, database connectivity, Kubernetes Service endpoints, and Jenkins agent cleanup.

## 2. Jenkins Environment Recovery

### 2.1. EC2 and Persistent Storage Verification

The Jenkins EC2 instance was restarted after a previous shutdown.

| Component | Result |
|---|---|
| EC2 instance status | Running |
| System status check | Passed |
| Instance status check | Passed |
| Attached EBS status check | Passed |
| Persistent volume | Attached |
| Persistent filesystem | ext4 |
| Mount point | `/mnt/jenkins-data` |
| Persistent volume capacity | 20 GiB |
| Failed systemd units | 0 |

The existing Jenkins data volume remained attached to the same EC2 instance.

The persistent filesystem was mounted successfully without reinitialization or formatting.

### 2.2. SSH Access Recovery

The Jenkins public IP address changed following the EC2 Stop/Start operation. The administrator's public IP address had also changed.

The Jenkins security group was updated through the Terraform Compute root module using the new administrator SSH CIDR.

Terraform planned an in-place security group update:

```text
Plan: 0 to add, 1 to change, 0 to destroy.
```

No EC2 instance or persistent EBS volume replacement was required.

SSH access was restored, and a subsequent Terraform plan reported no changes.

### 2.3. Jenkins Startup

The Jenkins systemd service was started manually:

```bash
sudo systemctl start lacdau-jenkins
```

The startup process successfully completed the persistent storage validation and Docker Compose startup.

Jenkins was accessed through an SSH tunnel. The controller remained bound to the EC2 loopback interface rather than being exposed directly to the public network.

The administrator password was reset using a temporary Jenkins initialization script without disabling authentication.

Successful login confirmed that all eight existing Jenkins jobs and their build histories remained available.

## 3. Deployment Configuration

The application deployment reused the existing AWS CD pipeline, Helm chart, environment-specific values, and Kubernetes credentials.

| Component | Configuration |
|---|---|
| AWS region | `ap-southeast-1` |
| EKS cluster | `do2606` |
| Kubernetes namespace | `bdduong-ns` |
| Jenkins Kubernetes context | `lacdau-aws` |
| Deployment agent | Dynamic Docker agent |
| Helm chart | `web-app` |
| Chart version | `0.1.0` |
| Infrastructure revision | `98cd703` |
| Application source revision | `d546d5b` |

The shared ECR repository was used for all three applications:

```text
040954566426.dkr.ecr.ap-southeast-1.amazonaws.com/do2606/bdduong
```

Previously published images were verified to remain available in ECR.

No additional CI build or pipeline modification was required.

## 4. Application Deployment

Each CD pipeline was triggered manually using the AWS environment and its corresponding existing image tag.

### 4.1. Auth Server

| Parameter | Value |
|---|---|
| Jenkins job | `lacdau-auth-cd` |
| Build number | 2 |
| Environment | `aws` |
| Image tag | `lacdau-auth-ci-1-d546d5b` |
| Helm release | `auth` |
| Helm revision | 1 |
| Deployment time | 14:48:28 UTC |
| Rollout duration | Approximately 36 seconds |
| Pipeline result | SUCCESS |

The Auth Server started successfully using the PROD profile.

Application logs confirmed PostgreSQL connectivity, Hikari connection pool initialization, JPA initialization, and successful Tomcat startup on port 8080.

The Auth Server Pod reached the Ready state without container restarts.

### 4.2. Backend

| Parameter | Value |
|---|---|
| Jenkins job | `lacdau-backend-cd` |
| Build number | 1 |
| Environment | `aws` |
| Image tag | `lacdau-backend-ci-1-d546d5b` |
| Helm release | `backend` |
| Helm revision | 1 |
| Deployment time | 14:54:16 UTC |
| Rollout duration | Approximately 32 seconds |
| Pipeline result | SUCCESS |

The Backend deployment completed successfully.

The application Pod reached the Ready state without container restarts.

### 4.3. Dashboard

| Parameter | Value |
|---|---|
| Jenkins job | `lacdau-dashboard-cd` |
| Build number | 2 |
| Environment | `aws` |
| Image tag | `lacdau-dashboard-ci-1-d546d5b` |
| Helm release | `dashboard` |
| Helm revision | 1 |
| Deployment time | 14:55:52 UTC |
| Rollout duration | Approximately 4 seconds |
| Pipeline result | SUCCESS |

The Dashboard deployment completed successfully using the AWS runtime configuration.

The application Pod reached the Ready state without container restarts.

## 5. Post-deployment Validation

### 5.1. Kubernetes Workloads

All application Deployments and the PostgreSQL StatefulSet reached their expected replica counts.

| Workload | Ready | Status |
|---|---|---|
| Auth Deployment | 1/1 | Available |
| Backend Deployment | 1/1 | Available |
| Dashboard Deployment | 1/1 | Available |
| PostgreSQL StatefulSet | 1/1 | Ready |

All four Pods were Running and Ready, with zero container restarts.

### 5.2. Kubernetes Services

| Service | Type | Service Port | Target Port |
|---|---|---:|---:|
| auth | ClusterIP | 80 | 8080 |
| backend | ClusterIP | 80 | 8080 |
| dashboard | ClusterIP | 80 | 80 |
| postgres | ClusterIP | 5432 | 5432 |

EndpointSlice inspection confirmed that the Services referenced their corresponding application and database Pod IP addresses.

### 5.3. Helm Releases

| Release | Revision | Status |
|---|---:|---|
| auth | 1 | deployed |
| backend | 1 | deployed |
| dashboard | 1 | deployed |
| postgres | 1 | deployed |

All application releases were installed successfully using the shared `web-app` Helm chart.

### 5.4. PostgreSQL Persistent Storage

The existing PostgreSQL PersistentVolumeClaim remained bound after application deployment.

| Attribute | Value |
|---|---|
| PVC | `data-postgres-0` |
| Capacity | 2 GiB |
| Access mode | ReadWriteOnce |
| StorageClass | `auto-ebs-sc` |
| Status | Bound |

No database storage replacement or additional database restoration was performed during application deployment.

## 6. Jenkins Resource and Agent Cleanup

After all three CD pipelines completed, the Jenkins EC2 instance was inspected.

Only the Jenkins controller container remained. No deployment agent containers or additional agent-specific Docker networks were observed.

| Resource | Observed value |
|---|---|
| Total memory | 3.7 GiB |
| Used memory | 808 MiB |
| Available memory | 2.7 GiB |
| Swap usage | 0 |
| Root filesystem capacity | 20 GiB |
| Root filesystem usage | 6.1 GiB |
| Root filesystem utilization | 31% |

The existing Jenkins EC2 instance successfully executed all three sequential application deployments.

These measurements represent post-deployment resource usage rather than peak resource consumption.

## 7. Validation Summary

| Validation | Result |
|---|---|
| Jenkins EC2 recovery | PASS |
| Persistent Jenkins storage | PASS |
| Terraform-managed SSH access recovery | PASS |
| Existing Jenkins jobs and build histories | PASS |
| Existing ECR image availability | PASS |
| Auth CD pipeline | PASS |
| Backend CD pipeline | PASS |
| Dashboard CD pipeline | PASS |
| Kubernetes workload readiness | PASS |
| Kubernetes Service endpoints | PASS |
| Helm release status | PASS |
| PostgreSQL PVC preservation | PASS |
| Deployment agent container cleanup | PASS |

## 8. Scope and Limitations

- Application deployments were executed sequentially using existing ECR images.
- Each application was deployed with a single replica.
- Jenkins resource measurements were collected after deployment rather than during peak execution.
- Docker volume and build cache cleanup were not independently verified.
- Public HTTPS routing, OAuth integration, and end-to-end application functionality are covered in Phase 05.06.
- Automatic rollback validation is covered in Phase 06.03.

## 9. Outcome

The Lacdau Auth Server, Backend, and Dashboard were successfully deployed to AWS EKS using the existing Jenkins CD pipelines.

All application workloads and PostgreSQL were Running and Ready, with valid Service endpoints and deployed Helm releases.

The environment was ready for shared ALB Ingress deployment and public application validation.