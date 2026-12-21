# Phase 03.01 — CI/CD Strategy

**Status:** Proposed

## 1. Objectives

- Automate application build, testing, image publishing, and Kubernetes deployment.
- Support independent release cycles for Auth Server, Backend, and Dashboard.
- Provision build environments on demand.
- Reuse dependency caches without retaining application workspaces.
- Reuse existing Helm charts and deployment scripts.
- Establish a CI/CD architecture that can later support AWS EKS.

## 2. Architecture Overview

Jenkins will run outside the Kubernetes cluster on the Homelab Docker host.

The Jenkins Controller will manage pipelines, credentials, job scheduling, and dynamic agent provisioning.

Docker Plugin will provision temporary agent containers using the host Docker Engine. Agents will be removed according to their configured retention strategy.

The Kubernetes cluster will remain responsible for application workloads rather than CI workloads.

```text
GitHub
   |
Jenkins Controller
   |
Docker Cloud
   |
Dynamic Docker Agents
   |
   +-- Build and Test
   +-- Publish Container Images --> Docker Hub
   +-- Deploy Applications ------> Kind Cluster
```

## 3. Jenkins Infrastructure

A dedicated Jenkins Controller will be created for the final project.

The existing Jenkins lab will remain independent and will not share its Jenkins home volume with the final project.

The Controller will run using Docker Compose with persistent storage.

Build workloads will not execute directly on the Controller.

Automatic container restart will not be enabled by default because the Homelab is primarily used for learning and development.

## 4. Agent Provisioning Strategy

Dynamic Docker Agents are preferred over continuously running static agents.

### 4.1. Agent Templates

| Agent | Toolchain | Responsibility |
|---|---|---|
| Java | JDK, Maven, Docker CLI | Build and test Auth Server and Backend |
| Frontend | Node.js, npm, Docker CLI | Build and test Dashboard |
| Deployment | Helm, kubectl | Deploy and validate Kubernetes releases |

Agents will be provisioned on demand and removed after completing their assigned workloads according to the configured retention strategy.

The initial implementation will validate a single dynamic agent before introducing application-specific templates.

### 4.2. Agent Connection

Docker Attach is the preferred connection method because the Jenkins Controller and dynamic agents share the same Docker Engine.

Unlike the previous lab, which used static inbound agents connected through WebSocket, the Controller will manage agent connections through the Docker API.

This approach avoids maintaining SSH servers, manually configured agent names, and static agent secrets.

Agent images will be based on `jenkins/agent:jdk21`, subject to compatibility validation during implementation.

### 4.3. Agent Concurrency

Each dynamic agent will execute one workload at a time.

The initial concurrency configuration is:

| Configuration | Value |
|---|---:|
| Controller Executors | 0 |
| Docker Cloud Container Cap | 2 |
| Java Instance Cap | 1 |
| Frontend Instance Cap | 1 |
| Deployment Instance Cap | 1 |
| Executors per Agent | 1 |

Concurrent executions of the same pipeline job will be disabled using `disableConcurrentBuilds()`.

Different application pipelines may execute concurrently within the configured cloud and template limits.

The Java instance cap also prevents simultaneous Java builds from writing to the shared Maven dependency cache during the initial implementation.

Concurrency limits and agent resource allocation may be adjusted based on observed Homelab resource utilization.

## 5. Container Build Strategy

Docker-outside-of-Docker (DooD) will be used for container image builds.

Build agents will communicate with the Docker Engine of the Homelab through the mounted Docker socket.

This approach avoids running a separate Docker daemon inside each agent and allows reuse of existing images and Docker build caches.

The Jenkins Controller will also require Docker API access to provision dynamic agents.

Docker-in-Docker and Kubernetes-based build agents are outside the initial scope.

## 6. Storage and Caching Strategy

Agent containers and application workspaces will be temporary.

Dependency caches will be stored independently of agent containers using persistent Docker volumes.

| Resource | Storage strategy |
|---|---|
| Jenkins configuration | Persistent Jenkins home volume |
| Agent containers | Ephemeral |
| Application workspace | Ephemeral |
| npm cache | Persistent Docker volume |
| Maven local repository | Persistent Docker volume |
| Docker build cache | Host Docker Engine |
| Test reports | Jenkins build records |
| Build artifacts | Jenkins artifact storage |
| Application images | Docker Hub |

The frontend pipeline will use `npm ci` to install dependencies according to the committed lockfile.

The Maven pipeline will reuse downloaded dependencies while performing a clean application build.

Installed `node_modules` directories and application build outputs will not be shared between builds.

Cache permissions, concurrent access, and storage cleanup policies must be validated during implementation.

## 7. Repository Organization

The application repository will contain application source code, tests, Dockerfiles, and application-specific Jenkinsfiles.

The infrastructure repository will contain Jenkins infrastructure, Helm charts, environment-specific values, and deployment scripts.

### Application Repository

```text
project-2024/
└── shop/
    ├── auth-server/
    │   ├── Dockerfile
    │   └── Jenkinsfile
    ├── backend/
    │   ├── Dockerfile
    │   └── Jenkinsfile
    └── dash-board/
        ├── Dockerfile
        └── Jenkinsfile
```

### Infrastructure Repository

```text
final-project/
├── charts/
├── cluster/
├── database/
├── docs/
├── envs/
├── jenkins/
│   ├── compose.yaml
│   ├── .env.example
│   ├── controller/
│   │   ├── Dockerfile
│   │   └── plugins.txt
│   └── agents/
│       ├── java.Dockerfile
│       ├── frontend.Dockerfile
│       └── deployment.Dockerfile
├── networking/
├── proxy/
├── scripts/
├── values/
└── README.md
```

## 8. Pipeline Strategy

Each application will initially have an independent pipeline.

The proposed pipeline lifecycle is:

1. Checkout application source code.
2. Install or resolve dependencies.
3. Run static validation and automated tests.
4. Build the application artifact.
5. Archive artifacts and publish test reports.
6. Build the container image.
7. Publish the image to Docker Hub.
8. Deploy the selected image using Helm.
9. Verify rollout status and application health.

Failed validation or testing must prevent image publishing and deployment.

Image tags will include build and source revision identifiers to support traceability and rollback.

Monorepo change detection and automatic triggers will be introduced after the individual pipelines are validated.

## 9. Testing Strategy

Frontend validation will include TypeScript type checking and Vitest unit tests.

Java applications will use Maven-based build and test execution.

Database-dependent integration tests will use an isolated PostgreSQL test environment initialized with the required seed data.

Test workloads must not modify the running application database.

Temporary test resources must be cleaned up after pipeline execution, including failed builds.

## 10. Deployment Strategy

Existing Helm charts and deployment scripts will be reused.

Deployment scripts will be extended to support explicit application image tags and environment selection.

The local deployment target will remain the `lacdau` namespace in the Kind cluster.

Dashboard and Backend will use rolling updates.

Auth Server will retain its existing Recreate strategy due to its current session and signing-key architecture.

Deployment validation will include rollout status, readiness checks, and application smoke tests.

Rollback behavior and deployed-version tracking must be defined and tested during implementation.

Deployment agents will communicate directly with the Kubernetes API using Helm and kubectl.

Unlike the previous Docker Compose deployment lab, SSH-based remote deployment is not required in the proposed architecture.

Kubernetes API connectivity, authentication, and deployment permissions must be validated during implementation.

## 11. Security Considerations

- Store repository, registry, and deployment credentials in Jenkins Credentials.
- Do not commit secrets, access tokens, or kubeconfig credentials.
- Restrict deployment credentials to stages that require them.
- Avoid executing untrusted pipelines on agents with Docker socket access.
- Restrict Jenkins Controller executors to prevent application builds on the Controller.
- Limit agent concurrency to protect Homelab resources.

Docker socket access provides extensive control over the host Docker Engine and is effectively a privileged capability.

Agent separation on a shared Docker host provides operational separation but does not establish a strong security boundary.

The initial architecture is intended for a trusted Homelab environment rather than a multi-tenant production CI platform.

## 12. Implementation Roadmap

| Phase | Description |
|---|---|
| 03.01 | CI/CD Strategy |
| 03.02 | Jenkins Infrastructure and Dynamic Agent Provisioning |
| 03.03 | Dashboard CI |
| 03.04 | Java CI and Integration Testing |
| 03.05 | Kubernetes Continuous Deployment |
| 03.06 | Pipeline Automation |
| 03.07 | End-to-End CI/CD Validation |

## 13. Acceptance Criteria

- Jenkins Controller can provision dynamic Docker agents.
- Agent containers are released after pipeline execution.
- Dependency caches survive agent recreation.
- Application pipelines produce traceable container images.
- Failed tests prevent deployment.
- Helm deployments can be executed automatically.
- Deployment failures are detected and rollback behavior is validated.
- The pending Dashboard API URL fix is deployed and verified through Jenkins.
## 14. Limitations and Deferred Decisions

- Jenkins Controller is a single instance without high availability.
- Docker socket access is accepted as a Homelab security trade-off.
- Docker Attach compatibility and agent lifecycle behavior require validation.
- Initial concurrency limits are provisional and have not been benchmarked.
- Agent CPU and memory limits are not finalized.
- Maven cache concurrency is restricted initially and requires further validation before increasing Java agent capacity.
- Kubernetes connectivity and deployment permissions require configuration.
- Artifact retention and cache cleanup policies are not finalized.
- Jenkins Configuration as Code is deferred until the initial configuration is validated.
- AWS-specific registry, authentication, and deployment configuration will be introduced in later phases.