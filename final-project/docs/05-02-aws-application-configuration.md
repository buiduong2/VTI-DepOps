# Phase 05.02 — AWS Application Configuration

## 1. Objective

Prepare application deployment configurations for AWS EKS while preserving the existing local architecture, Helm charts, and CI/CD implementation.

## 2. Implementation

### 2.1. AWS Environment Assessment

Reviewed the previous Chat Support deployment on the Management EC2 instance.

Identified reusable AWS infrastructure configurations:

- EKS cluster: `do2606`
- Namespace: `bdduong-ns`
- StorageClass: `auto-ebs-sc`
- ECR repository: `do2606/bdduong`
- IngressClass: `alb`
- Shared ALB IngressGroup: `alb-do2606-group`

The previous lab was used as a configuration reference without importing its source files into the final project.

### 2.2. AWS Helm Values

Created the following environment-specific values:

- `values/aws/postgres.yaml`
- `values/aws/auth.yaml`
- `values/aws/backend.yaml`
- `values/aws/dashboard.yaml`

Changes:

- Configured PostgreSQL to use `auto-ebs-sc` with a 2 GiB persistent volume.
- Configured application images to use the existing ECR repository.
- Set temporary image tags to `not-built-yet` until AWS CI builds are available.
- Extended the shared web-app chart to support optional Service annotations.
- Configured ALB health check paths for each application.

Existing resource configurations, deployment strategies, Kubernetes probes, Service names, and ports were preserved.

### 2.3. Deployment Scripts

Extended `scripts/common.sh` with environment resolution.

Updated the following scripts to support both `local` and `aws` environments:

- `apply-secrets.sh`
- `apply-configmaps.sh`
- `deploy-postgres.sh`
- `restore-database.sh`

The scripts select environment-specific configuration paths, namespaces, and Kubernetes contexts.

Local remains the default environment.

Added required-file preflight checks before applying Secrets.

The existing `deploy-app.sh` and Jenkins pipelines were preserved.

### 2.4. AWS Environment Templates

Created four environment templates under `envs/aws/`.

Configured public application origins:

| Application | Domain |
|---|---|
| Dashboard | bdduong-lacdau-dashboard.do2606.click |
| Auth | bdduong-lacdau-auth.do2606.click |
| Backend | bdduong-lacdau-api.do2606.click |

Updated OAuth callbacks, logout redirects, CORS origins, and frontend runtime configuration to use HTTPS.

Preserved internal Kubernetes Service communication.

Verified that runtime environment files are excluded from Git. Only templates containing placeholder credentials were committed.

### 2.5. AWS Ingress

Created `networking/aws/ingress.yaml`.

Preserved the centralized Ingress architecture with three host-based routing rules.

Configured:

- IngressClass: `alb`
- IngressGroup: `alb-do2606-group`
- Target type: `ip`
- Listener ports: HTTP 80 and HTTPS 443

Application-specific ALB health checks are configured through Service annotations.

Verified the existing shared ALB:

- State: active
- Scheme: internet-facing
- HTTP listener: port 80
- HTTPS listener: port 443
- HTTP-to-HTTPS redirect: HTTP 301
- Existing ACM certificate attached

No shared ALB settings or DNS records were modified.

## 3. Validation Results

| Test | Result |
|---|---|
| Local application Helm lint | PASS — 3/3 |
| AWS application Helm lint | PASS — 3/3 |
| AWS PostgreSQL Helm lint | PASS |
| PostgreSQL PVC template | PASS |
| Local Service template rendering | PASS — 3/3 |
| AWS Service template rendering | PASS — 3/3 |
| Bash syntax validation | PASS — 6/6 |
| Local environment resolution | PASS |
| AWS environment resolution | PASS |
| Default environment resolution | PASS |
| Unsupported environment rejection | PASS |
| Incorrect Kubernetes context rejection | PASS |
| Environment template validation | PASS |
| Git ignore verification | PASS |
| Ingress client-side dry-run | PASS |
| Homelab repository synchronization | PASS |
| Management EC2 repository synchronization | Pending |

## 4. Git Commits

- `9b00d9d` — feat(helm): add AWS deployment values and service annotations
- `f7853ec` — feat(deploy): support local and AWS infrastructure environments
- `e9b1e1c` — feat(config): add AWS application environment templates
- `b029bdf` — feat(networking): add shared ALB ingress for AWS

## 5. Blockers and Limitations

- The EKS cluster currently has no worker nodes.
- AWS Load Balancer Controller has zero available replicas.
- AWS application images have not been built and pushed to ECR.
- Runtime credentials and project DNS records have not been created.
- Actual EBS provisioning, image pulling, ALB reconciliation, HTTPS routing, and application integration remain unverified.
- Customer and Chat environment variables were preserved because their applications are outside the project scope.
- Deployment scripts were validated statically but have not been executed against AWS.

## 6. Status

Configuration preparation completed.

Runtime deployment and integration validation remain pending until the required AWS infrastructure becomes available.