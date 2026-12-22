# Phase 03.03 – Dashboard CI Pipeline

**Status:** Completed – CI implementation and validation

## 1. Pipeline Configuration

- Created `shop/dash-board/Jenkinsfile.k8s` for Kubernetes-oriented CI.
- Preserved the existing Docker Compose-oriented Jenkinsfile.
- Configured the `lacdau-dashboard` Pipeline job using Pipeline from SCM.
- Configured a dedicated read-only GitHub Deploy Key for Homelab Jenkins.
- Configured Docker Hub authentication using a dedicated access token.
- Executed the pipeline on dynamically provisioned frontend agents.

## 2. Pipeline Stages

1. Checkout
2. Install Dependencies
3. Generate Types
4. Type Check
5. Unit Test
6. Build Application
7. Archive Artifacts
8. Build Docker Image
9. Push Docker Image

The application is built using Vite runtime mode to support environment-independent container images.

## 3. Build Validation

| Metric | Build #1 | Build #2 |
|---|---|---|
| Git commit | `6ec8c9e` | `e31558f` |
| Dependency installation | 12s | 7s |
| Application build | 7.07s | 7.01s |
| Unit tests | 6/6 passed | 6/6 passed |
| Result | SUCCESS | SUCCESS |

JUnit test results and application artifacts were successfully recorded by Jenkins.

## 4. Published Container Image

- Repository: `duongbd1997/lacdau-dashboard`
- Tag: `ci-2-e31558f`
- Platform: `linux/amd64`
- Tag convention: `ci-{build_number}-{short_commit}`

Registry digest reported by Docker push:

`sha256:218cb57cf7520a747bd279c9b642d6553ba2674d1b9f05b12580a0f8729cac6d`

The image and attestation manifests were verified against Docker Hub.

## 5. Infrastructure Validation

- Dynamic frontend agents were removed after pipeline execution.
- Archived artifacts remained accessible after agent removal.
- Docker images remained available on the Homelab Docker Engine.
- Persistent npm cache was retained across agent lifecycles.
- Docker base image caching and registry layer reuse were observed.
- Runtime `config.js` contained an empty configuration object.
- No references to `homelab.local` or `lacdau.test` were found in the generated JavaScript assets.

## 6. Known Limitations

- npm reported 42 dependency vulnerabilities, including 6 critical and 24 high-severity findings.
- Dependency security scanning is not enforced as a pipeline quality gate.
- Environment configuration verification was limited to known hostnames.
- Docker image and build cache retention policies have not been implemented.
- Image tags are not enforced as immutable.
- Image index digest was recorded from the push output but not independently verified.
- Kubernetes deployment and application smoke testing are deferred to the CD phase.
- Pipeline execution is currently triggered manually.

## 7. Outcome

The Dashboard CI pipeline successfully builds, tests, packages, and publishes a container image using ephemeral Jenkins agents and persistent build infrastructure.

The published image is available for subsequent Kubernetes deployment validation.