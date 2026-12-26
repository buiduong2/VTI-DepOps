# 04.06.05 — Pipeline Job Configuration

**Phase:** 04 — AWS Infrastructure Provisioning  
**Date:** 2026-12-26  
**Status:** Configuration completed

## 1. Objective

Reuse the existing Homelab CI/CD pipelines on AWS Jenkins while maintaining a shared implementation for both deployment environments.

## 2. Controller Environment Configuration

Configured the global environment variable `LACDAU_ENVIRONMENT` through JCasC.

| Controller | Environment |
|---|---|
| Homelab Jenkins | local |
| AWS Jenkins | aws |

Validated environment variable propagation to Jenkins agents.

## 3. CI Pipeline Adaptation

Updated the Dashboard, Auth, and Backend CI Jenkinsfiles to support environment-specific container registries.

| Configuration | Local | AWS |
|---|---|---|
| Registry | Docker Hub | AWS ECR |
| Authentication | Jenkins credentials | EC2 IAM instance role |
| Repository | Application-specific | Shared ECR repository |
| Image tag | ci-BUILD-SHA | lacdau-APP-ci-BUILD-SHA |

Implemented a configuration preparation stage, registry-specific authentication, environment-specific image tagging, and dynamic CD trigger parameters.

Preserved existing build, test, artifact, and cleanup stages.

Automatic deployment remains disabled by default.

## 4. CD Pipeline Adaptation

Updated the shared CD Jenkinsfile and deployment script.

Modified files:

- `jenkins/pipelines/Jenkinsfile.cd`
- `scripts/deploy-app.sh`

| Configuration | Local | AWS |
|---|---|---|
| Kubernetes context | kind-lacdau | lacdau-aws |
| Namespace | lacdau | bdduong-ns |
| Kubeconfig credential | lacdau-local-kubeconfig | lacdau-aws-kubeconfig |
| Helm values directory | values/local | values/aws |

Implemented controller environment validation, deployment environment validation, and AWS application-specific image tag validation.

Preserved the existing Helm atomic deployment, rollback, and rollout verification mechanisms.

## 5. Pipeline Job Import

Updated the three CD Job XML files to support both deployment environments.

Reused the existing six Job XML configurations without maintaining separate environment-specific copies.

Imported the following Jobs into AWS Jenkins using Jenkins CLI:

- lacdau-dashboard-ci
- lacdau-auth-ci
- lacdau-backend-ci
- lacdau-dashboard-cd
- lacdau-auth-cd
- lacdau-backend-cd

Executed Jenkins CLI using the Java runtime inside the Controller container. No additional Java installation was required on the EC2 host.

## 6. Troubleshooting

### CLI Authentication Failure — HTTP 401

Cause: The Jenkins display name was used instead of the actual user ID.

Resolution: Corrected the authentication username and verified API token authentication through the REST API.

### WebSocket Origin Rejection — HTTP 403

Cause: The CLI connection URL did not match the configured Jenkins URL used through the SSH tunnel.

Resolution: Switched Jenkins CLI to HTTP transport using the `-http` option.

No Jenkins security settings were disabled.

## 7. Configuration Validation

Verified imported Job configurations through Jenkins CLI and Jenkins Script Console.

| Validation | Result |
|---|---|
| Controller environment | PASSED |
| Controller executors disabled | PASSED |
| Six Pipeline Jobs imported | PASSED |
| SCM repository configuration | PASSED |
| Git credential references | PASSED |
| Jenkinsfile paths | PASSED |
| Lightweight checkout configuration | PASSED |
| Concurrent builds disabled | PASSED |
| Automatic triggers disabled | PASSED |
| CI parameter defaults | PASSED |
| CD parameter defaults | PASSED |
| Bash syntax validation | PASSED |
| Application repository synchronization | PASSED |

All six imported Jobs remained unexecuted during configuration validation.

## 8. Implementation Commits

| Repository | Commit | Description |
|---|---|---|
| Infrastructure | 013a5d2 | Controller-specific deployment environment |
| Application | d546d5b | Docker Hub and AWS ECR support |
| Infrastructure | 04c6333 | AWS EKS deployment support |
| Infrastructure | 2a5300c | Local and AWS deployment Job parameters |

## 9. Cleanup

Removed temporary Jenkins CLI authentication and executable files.

Cleared temporary shell variables and helper functions.

Temporary API token revocation remains pending confirmation.

## 10. Limitations

- Full CI/CD pipeline execution has not been validated.
- Actual ECR image push and EKS application deployment have not been tested.
- Lightweight SCM checkout execution remains unverified.
- AWS application Helm values will be prepared in Phase 05.
- Existing Homelab CD Job parameters have not been explicitly re-imported.
- The shared ECR repository uses mutable image tags.
- Automatic GitHub build triggers remain disabled.

## 11. Outcome

AWS Jenkins has been configured with six reusable CI/CD Pipeline Jobs.

Both Homelab and AWS environments share the same application Jenkinsfiles, deployment pipeline, deployment script, and Job configuration definitions.

Runtime CI/CD integration testing is deferred to Phase 06.