# Phase 03.05 — Shared CD Pipeline

## Objective

Implement a reusable CD pipeline to deploy application images produced by independent CI pipelines to the local Kubernetes cluster.

## 1. Deployment Agent

- Created `jenkins/agents/deployment.Dockerfile`.
- Installed kubectl v1.37.2 and Helm v3.22.1.
- Built the `lacdau-jenkins-deployment:local` image.
- Configured a dynamic Docker agent with the `deployment` label.
- Connected deployment agents to the Kind Docker network.
- Configured an instance capacity of one.
- Verified automatic agent cleanup after pipeline execution.

## 2. Kubernetes Authentication and Authorization

- Created a dedicated `jenkins-deployer` ServiceAccount.
- Configured namespace-scoped Role and RoleBinding resources.
- Generated a ServiceAccount token and dedicated kubeconfig.
- Stored the kubeconfig as a Jenkins Secret File credential named `lacdau-local-kubeconfig`.
- Verified authenticated Kubernetes and Helm access from dynamic agents.
- Verified permitted deployment operations and denied operations outside the target namespace.

## 3. Deployment Script

Extended `scripts/deploy-app.sh` to accept three arguments:

- Application
- Environment
- Image tag

Implemented:

- Application and environment validation.
- Docker image tag validation.
- Kubernetes context verification.
- Environment-specific Helm values selection.
- Helm upgrade with readiness waiting.
- Kubernetes rollout verification.
- Deployment status and image reporting.

## 4. Shared Jenkinsfile

Created `jenkins/pipelines/Jenkinsfile.cd` with the following stages:

1. Checkout
2. Prepare Deployment
3. Deploy Application

The pipeline resolves the target application from the Jenkins job name and accepts `ENVIRONMENT` and `IMAGE_TAG` parameters.

Kubernetes credentials are injected only during deployment.

Build display names include the build number, target environment, and deployed image tag.

## 5. CD Jobs

Created three independent Jenkins jobs using the same shared Jenkinsfile:

- `lacdau-dashboard-cd`
- `lacdau-auth-cd`
- `lacdau-backend-cd`

All jobs retrieve deployment configuration from the infrastructure repository using the `lacdau-infra-github-ssh` credential.

## 6. Deployment Validation

| Application | Image tag | Helm revision | Ready |
|---|---|---|---|
| Dashboard | ci-3-500d948 | 2 | 1/1 |
| Auth | ci-2-8d5336f | 2 | 1/1 |
| Backend | ci-1-911cb58 | 2 | 1/1 |

Validation results:

- All three CD pipelines completed successfully.
- Running container image digests matched the images published by CI.
- All application pods were running without restarts at validation time.
- PostgreSQL remained at Helm revision 1.
- Dynamic deployment agents were removed after execution.
- Dashboard, Auth JWKS, and Backend category endpoints returned HTTP 200 through the reverse proxy.

## 7. Application Smoke Testing

Verified:

- Authentication.
- Product listing and details.
- Product update and persistence.
- Order listing.
- User listing.

The previously identified duplicate-slash API URL issue was resolved and verified through a successful product update request.

## 8. Known Issues and Limitations

- Order filtering is partially implemented, with inconsistent stage query parameters between Dashboard and Backend.
- Order type filtering is not supported by the current Backend implementation.
- Logout was not explicitly validated.
- Kubernetes credentials use a long-lived ServiceAccount token for the local lab.
- Helm permissions include namespace-wide Secret access.
- Auth Server deployment may interrupt existing authentication sessions.
- Deployment currently supports only the local environment.
- CI and CD jobs are triggered manually.
- Automatic rollback and zero-downtime deployment have not been validated.

## Result

Completed independent CI and CD pipelines for all three applications.

The local Kubernetes environment now runs application images produced by Jenkins CI and deployed through a shared, parameterized CD pipeline.