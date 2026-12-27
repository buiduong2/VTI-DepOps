# Phase 04 — AWS Infrastructure Provisioning

## 04.06.03 — Docker Cloud Configuration

**Date:** 2026-12-26  
**Status:** Completed

### 1. JCasC Configuration

- Copied `jenkins/casc/aws.yaml` into the persistent Jenkins Home directory.
- Configured file ownership as `1000:1000` and permissions as `0640`.
- Verified file integrity using SHA256 checksums.
- Validated the configuration using the JCasC API.
- Applied the AWS configuration without restarting Jenkins.
- Verified the resulting runtime configuration through Script Console.

### 2. Docker Cloud Configuration

| Configuration | Value |
|---|---|
| Cloud name | AWS-Docker |
| Built-in executors | 0 |
| Container cap | 1 |
| Docker Host | unix:///var/run/docker.sock |
| Connection method | Attach |
| Pull strategy | PULL_NEVER |
| Agent mode | EXCLUSIVE |
| Idle timeout | 1 minute |

Configured three dynamic Docker Agent Templates:

| Agent | Image | Cache |
|---|---|---|
| frontend | lacdau-jenkins-frontend:local | npm |
| java | lacdau-jenkins-java:local | Maven |
| deployment | lacdau-jenkins-deployment:local | None |

Docker Socket access was enabled for Frontend and Java Agents only.

### 3. Functional Validation

Created the `lacdau-agent-validation` Pipeline with three sequential stages targeting the frontend, java, and deployment labels.

Verified:

- Dynamic Docker Agent provisioning.
- Agent execution as the Jenkins user.
- Workspace allocation.
- Docker Engine connectivity.
- Dependency cache permissions.
- Deployment Agent Docker Socket isolation.
- Automatic Agent Container cleanup.

### 4. Issues and Resolutions

#### 4.1 Unsupported Pipeline Option

The initial validation Pipeline failed during compilation because the `timestamps()` option was unavailable.

Resolution:

- Removed the unsupported option.
- Retained the existing plugin configuration.

#### 4.2 npm Cache Permission Failure

The Frontend Agent failed its cache permission check.

Root cause:

- The Frontend Image did not initialize `/home/jenkins/.npm`.
- Docker created the Named Volume with `root:root` ownership.
- The Jenkins user could not write to the mounted directory.

Runtime fix:

- Updated the existing npm cache volume ownership to `1000:1000`.
- Retained permissions as `0755`.
- Verified file creation and deletion as the Jenkins user.

Permanent fix:

Updated `jenkins/agents/frontend.Dockerfile`:

```dockerfile
RUN mkdir -p /home/jenkins/.npm \
    && chown jenkins:jenkins /home/jenkins/.npm
```

- Git commit: `8bc88c8`.
- Rebuilt the Frontend Agent Image on AWS.
- New Image ID: `82821e239852`.
- Verified write access using a fresh Named Volume.
- Removed the temporary test volume.

### 5. Final Validation Results

| Validation | Result |
|---|---|
| JCasC validation and application | PASSED |
| Docker Cloud connection | PASSED |
| Frontend Agent execution | PASSED |
| Java Agent execution | PASSED |
| Deployment Agent execution | PASSED |
| npm cache write access | PASSED |
| Maven cache write access | PASSED |
| Docker Socket isolation | PASSED |
| Agent cleanup | PASSED |
| Fresh Named Volume validation | PASSED |
| Final regression Pipeline | SUCCESS |

### 6. Current Limitations

- Application build and integration tests have not yet been executed on AWS Jenkins.
- ECR image publishing and EKS deployment remain untested through Jenkins Pipelines.
- Agent memory limits have not been configured.
- The Docker Cloud container cap does not restrict sibling containers created by CI jobs.
- Dependency cache volumes reside on the EC2 Docker Host rather than the dedicated Jenkins EBS data volume.
- Automatic JCasC loading during Controller startup has not been configured.

### 7. Next Step

04.06.04 — AWS Credentials Configuration