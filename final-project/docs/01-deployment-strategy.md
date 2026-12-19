# Deployment Strategy

## 1. Objectives

- Validate application deployment locally before deploying to AWS.
- Reuse existing Helm charts and deployment patterns from previous labs.
- Minimize environment-specific implementation.
- Separate infrastructure provisioning from application deployment.
- Automate repeatable operations using scripts and CI/CD pipelines.

## 2. Environment Strategy

| Component | Local | AWS |
|---|---|---|
| Kubernetes | Kind | Amazon EKS |
| Database | PostgreSQL on Kubernetes | Amazon RDS (planned) |
| Container images | Local images / registry | Amazon ECR |
| External access | Nginx and cloud-provider-kind | AWS ALB |
| Protocol | HTTP | HTTPS |
| TLS | Not required for local lab | AWS ACM |
| Deployment | Helm | Helm |
| CI/CD | Jenkins | Jenkins |
| Infrastructure | Kind configuration | Terraform |

## 3. Helm Strategy

Reuse the existing `web-app` and `postgresql` charts from the Chat Support lab.

The shared `web-app` chart will be used to deploy three independent Helm releases:

- auth
- backend
- dashboard

Environment-specific configurations will be maintained in separate values files.

Extend the shared chart only when an application requirement cannot be satisfied by the existing templates.

## 4. Application Deployment Strategy

### Auth Server

- Single replica.
- Recreate deployment strategy.
- Environment variables provided through Kubernetes Secrets.
- Startup, readiness, and liveness probes.

The current implementation uses in-memory sessions and generates RSA signing keys during application startup. Multiple replicas and overlapping application versions are therefore intentionally avoided.

This approach accepts temporary downtime during deployment.

### Backend API

- RollingUpdate deployment strategy.
- Stateless application design.
- Environment variables provided through Kubernetes Secrets.
- Startup, readiness, and liveness probes.
- Horizontal scaling to be validated.

### Dashboard

- Vue.js application built using Vite.
- Static files served by Nginx.
- Environment-specific frontend configuration provided at build time.
- RollingUpdate deployment strategy.
- HTTP health probes.

### PostgreSQL

- Persistent storage in the local Kubernetes environment.
- Database initialization and restoration managed separately from application deployment.
- Amazon RDS planned for the AWS environment.

## 5. Local Networking Strategy

Use a Kind cluster with one control-plane node and two worker nodes.

External traffic will be routed through an Nginx reverse proxy and cloud-provider-kind.

Planned local domains:

- dashboard.lacdau.test
- auth.lacdau.test
- api.lacdau.test

Local HTTPS is intentionally omitted to reduce infrastructure complexity.

A dedicated Chrome profile with explicitly trusted insecure origins will be used to support frontend features requiring a secure context.

This workaround is restricted to local development and testing. It must not be used in production.

## 6. Automation Strategy

Maintain small scripts with individual responsibilities:

- Cluster creation
- Prerequisite validation
- Secret and configuration management
- Database deployment
- Database restoration
- Application deployment
- Reverse proxy configuration

A top-level deployment script will orchestrate these operations.

Infrastructure provisioning and application deployment will remain independent.

## 7. Security Considerations

- Do not commit actual credentials, environment files, private keys, or sensitive database dumps.
- Validate the Kubernetes context before deployment.
- Restrict internal health and management endpoints from public access.
- Use HTTPS in the AWS environment.
- Avoid unnecessary application restarts.

## 8. Known Limitations and Pending Validation

- Auth Server does not currently support high availability.
- Backend horizontal scaling has not been validated.
- Frontend configuration is environment-specific at build time.
- Local OAuth2 behavior over HTTP requires validation.
- AWS resource availability and permissions must be confirmed.
- Monitoring and observability will be implemented after the core deployment and CI/CD workflows are completed.


## 9. Testing Strategy

The existing application contains tests that depend on PostgreSQL and predefined seed data.

The current test suite is not fully isolated from external dependencies, particularly in the Backend API and Auth Server.

### CI Testing Approach

- Provision an isolated PostgreSQL test environment.
- Restore the required seed data before executing database-dependent tests.
- Execute existing tests and collect test reports.
- Prevent test execution from modifying deployment databases.
- Clean up temporary test resources after pipeline execution.
- Perform smoke tests after application deployment.

### Scope and Limitations

- Existing application tests will be reused where possible.
- Full test isolation and comprehensive test coverage are outside the current project scope.
- Test dependencies and reproducibility must be validated before integrating the test suite into Jenkins.
- The CI pipeline should not silently ignore test failures.
- Further improvements to unit testing and integration testing may be implemented in the future.