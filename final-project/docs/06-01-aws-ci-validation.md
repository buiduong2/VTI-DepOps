# Phase 06.01 — AWS CI Validation

## 1. Objective

Validate application CI pipelines on the AWS Jenkins environment and publish deployable application images to Amazon ECR.

## 2. Execution Environment

- Jenkins EC2 instance type: `t3.medium`
- System memory: approximately 3.7 GiB
- Root EBS volume: 20 GiB
- Persistent Jenkins EBS volume: 20 GiB
- Jenkins Controller executors: 0
- Docker Cloud capacity: 1
- Build strategy: sequential execution
- Application source revision: `d546d5b`

Existing Jenkins pipelines, Docker agents, GitHub credentials, and IAM instance role were reused without modification.

## 3. CI Execution Results

| Application | Build | Result |
|---|---|---|
| Dashboard | #1 | SUCCESS |
| Auth | #1 | SUCCESS |
| Backend | #1 | SUCCESS |

All three pipelines successfully built application images and pushed them to Amazon ECR.

Auth and Backend pipelines successfully removed their temporary PostgreSQL containers and Docker networks during post-build cleanup.

Backend CI confirmed that automatic deployment can be disabled.

## 4. ECR Image Verification

Registry:

`040954566426.dkr.ecr.ap-southeast-1.amazonaws.com`

Repository:

`do2606/bdduong`

| Application | Image tag | Compressed size |
|---|---|---|
| Dashboard | lacdau-dashboard-ci-1-d546d5b | 27.80 MiB |
| Auth | lacdau-auth-ci-1-d546d5b | 126.25 MiB |
| Backend | lacdau-backend-ci-1-d546d5b | 126.02 MiB |

### Image Digests

Dashboard:

`sha256:908fb96fa89e2a020303b8581dde85610405398913889ad85b12d24884d5e1a6`

Auth:

`sha256:b61e352bae422184ee08ea6ce9ef3240b3062bfa17e0b9d73d217a448f3c1f7a`

Backend:

`sha256:c7512fc15d44e13b72bf6620661275c6c98bf8727a81df7a43dc311429cff379`

All image tags and digests were independently verified using the AWS CLI on the Management EC2 instance.

## 5. Resource Consumption

System memory was sampled approximately once per second during Auth and Backend pipeline execution.

| Metric | Auth CI + CD | Backend CI |
|---|---:|---:|
| Peak RAM used | 2,070 MiB | 2,152 MiB |
| Average RAM used | 1,253.92 MiB | 1,415.12 MiB |
| Minimum available RAM | 1,414 MiB | 1,332 MiB |
| Samples | 200 | 147 |

Root disk usage:

| Checkpoint | Used |
|---|---:|
| Before CI validation | 4.6 GiB |
| After Dashboard CI and CD | 4.8 GiB |
| After all CI builds | 6.0 GiB |

Final system state:

- Root disk utilization: 30%
- Available disk space: 14 GiB
- RAM used: approximately 1.0 GiB
- Available RAM: approximately 2.5 GiB
- Swap: not configured

The existing EC2 configuration was sufficient for the observed sequential CI workload.

No infrastructure resizing was required.

## 6. CI/CD Integration and Failed Deployment Cleanup

Dashboard and Auth CI builds triggered their corresponding CD pipelines with automatic deployment enabled.

Successfully verified:

- Upstream CI-to-CD triggering
- Environment parameter propagation
- Image tag propagation
- Dynamic deployment agent provisioning
- Infrastructure repository checkout
- Kubernetes authentication
- Helm deployment invocation

Both CD pipelines failed because the AWS Load Balancer Controller admission webhook was unavailable.

Error:

`no endpoints available for service "aws-load-balancer-webhook-service"`

Helm reported successful uninstallation of the failed installations through the atomic deployment option.

Subsequent namespace inspection confirmed:

- No Helm releases
- No Deployments
- No Services
- No Pods
- No ReplicaSets

Backend CI was executed with automatic deployment disabled.

## 7. Docker Cleanup Verification

After pipeline completion, only the Jenkins Controller container remained.

No temporary build agents, deployment agents, PostgreSQL test containers, or test networks remained.

Application images and build caches were retained.

## 8. Limitations

- EKS currently has no worker nodes.
- AWS Load Balancer Controller has zero available replicas.
- Successful AWS application deployment remains unverified.
- Dashboard peak memory consumption was not captured.
- Memory measurements represent host-level sampled usage.
- Detailed automated test counts were not collected during this validation.
- CPU peaks, concurrent build capacity, and long-term disk growth were not evaluated.
- ECR image pulling from EKS remains unverified.

## 9. Status

AWS CI validation completed successfully.

All three application images are available in Amazon ECR.

AWS CD and application integration validation remain pending until EKS infrastructure becomes available.