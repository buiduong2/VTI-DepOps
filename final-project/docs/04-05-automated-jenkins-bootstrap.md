# 04.05 — Automated Jenkins Bootstrap

**Phase:** 04 — AWS Infrastructure Provisioning  
**Status:** Completed  
**Date:** 2026-12-26

## 1. Objective

Prepare the Jenkins EC2 instance through a reusable bootstrap script, including Docker installation, persistent storage preparation, Jenkins image builds, runtime configuration, and protected service management.

The controller remains stopped until Jenkins Home is restored from the Homelab environment.

## 2. Environment

| Component | Configuration |
|---|---|
| Operating System | Amazon Linux 2023 |
| Instance Type | t3.medium |
| Architecture | x86_64 |
| Docker Engine | 25.0.18 |
| Docker Compose | v2.24.7 |
| Docker Buildx | 0.12.2-m.2 |
| Docker Socket GID | 993 |
| Root Volume | 30 GiB, XFS |
| Persistent Volume | 20 GiB, ext4 |
| Host User | ec2-user |

Docker Compose v2.24.7 was selected for compatibility with the existing Docker Engine and Buildx versions.

## 3. Implementation

### 3.1. Docker Runtime

- Installed and enabled Docker Engine.
- Installed Docker Compose as a system-wide CLI plugin.
- Verified the Compose binary checksum during installation.
- Configured Docker group membership for ec2-user.
- Discovered the Docker socket GID dynamically.
- Verified Docker access for both root and ec2-user.

### 3.2. AWS Compose Configuration

Created an AWS-specific Compose override while preserving the existing Homelab configuration.

- Bound Jenkins HTTP access to 127.0.0.1:8080.
- Configured JVM heap settings: -Xms256m -Xmx768m.
- Replaced the named Jenkins Home volume with a persistent EBS bind mount.
- Disabled automatic creation of the Jenkins Home bind-mount source.
- Preserved the Docker socket mount and dynamic group configuration.
- Kept automatic controller restart disabled.

### 3.3. Jenkins Images

Prepared four local Docker images:

| Image | Tag | Size |
|---|---|---:|
| lacdau-jenkins-controller | local | 551 MB |
| lacdau-jenkins-frontend | local | 883 MB |
| lacdau-jenkins-java | local | 758 MB |
| lacdau-jenkins-deployment | local | 435 MB |

The frontend and Java agent images use Docker CLI 25 for compatibility with the EC2 Docker Engine.

AWS CLI v2.44.8 was included in both build agent images using a multi-stage build.

AWS identity and ECR authentication were successfully verified from standalone agent containers using the EC2 instance profile, without static AWS credentials.

### 3.4. Persistent Storage Protection

Implemented storage validation before controller startup.

The validation script checks:

- Mount point availability.
- Expected filesystem UUID.
- ext4 filesystem type.
- Read-write mount status.
- Jenkins Home directory existence and mount location.
- Jenkins Home ownership and accessibility.

The systemd service uses RequiresMountsFor and ExecStartPre to prevent startup when storage validation fails.

### 3.5. Automated Bootstrap

Implemented `scripts/bootstrap-jenkins.sh` to orchestrate:

1. Argument parsing and environment validation.
2. System dependency checks.
3. Docker Engine preparation.
4. Jenkins runtime state verification.
5. Docker Compose installation.
6. Docker permissions configuration.
7. Persistent storage preparation and validation.
8. Controller and agent image builds.
9. Runtime configuration installation.
10. systemd service installation.
11. Final environment summary.

The bootstrap reuses existing storage scripts and requires an explicit `--initialize` flag before initializing a blank EBS filesystem.

Execution:

```bash
sudo ./scripts/bootstrap-jenkins.sh <ebs-volume-id>
```

### 3.6. Runtime Configuration

Separated the Git source directory from the installed runtime configuration.

```text
/opt/lacdau/jenkins/
├── .env
├── compose.yaml
├── compose.aws.yaml
└── scripts/
    └── validate-jenkins-storage.sh
```

Runtime files are owned by root. The installed systemd service no longer references scripts or Compose files directly from the Git repository.

Service configuration:

- Service: lacdau-jenkins.service
- Working directory: /opt/lacdau/jenkins
- Startup: Docker Compose up with --no-build and --pull never
- Shutdown: Docker Compose down
- Service type: oneshot
- RemainAfterExit: yes
- Automatic startup: disabled

## 4. Persistent Storage

| Property | Value |
|---|---|
| EBS Volume | vol-0e448bebc8dcef6ba |
| Mount Point | /mnt/jenkins-data |
| Jenkins Home | /mnt/jenkins-data/jenkins_home |
| Filesystem UUID | a7133a93-2b73-46fd-b9c8-f652dc8896a2 |
| Ownership | 1000:1000 |
| Directory Permission | 0750 |

The existing filesystem and persistent mount configuration were preserved throughout repeated bootstrap executions.

## 5. Validation Results

| Test | Result |
|---|---|
| TC01 — Valid parameters | Passed |
| TC02 — Initialization flag parsing | Passed |
| TC03 — Invalid volume ID | Passed |
| TC04 — Unknown argument | Passed |
| TC05 — Non-root execution | Passed |
| TC06 — Different working directory | Passed |
| TC07 — Docker runtime preparation | Passed |
| TC08 — Repeated runtime preparation | Passed |
| TC09 — Docker runtime verification | Passed |
| TC10 — Initial storage state capture | Passed |
| TC11 — Storage and image preparation | Passed |
| TC12 — Post-bootstrap verification | Passed |
| TC13 — Complete bootstrap execution | Passed |
| TC14 — Runtime installation | Passed |
| TC15 — Installed Compose configuration | Passed |
| TC16 — Installed systemd service | Passed |
| TC17 — Full bootstrap idempotency | Passed |
| TC18 — Positive and negative startup protection | Passed |
| TC19 — Final environment verification | Passed |

Repeated bootstrap execution produced identical checksums for the selected configuration files and persistence marker.

Positive and negative systemd startup paths were verified using temporary harmless command overrides. All test overrides were removed afterward.

Storage validation also rejected an unmounted filesystem in an isolated mount namespace without affecting the host mount.

## 6. Final Environment State

| Component | Status |
|---|---|
| Docker Engine | Active |
| Docker Compose | Available |
| Persistent EBS | Mounted |
| Storage Validation | Passed |
| Jenkins Images | Four images available |
| Runtime Configuration | Installed |
| systemd Service | Installed |
| Jenkins Containers | None |
| Jenkins Service | Inactive |
| Jenkins Autostart | Disabled |

Final resource assessment:

- Root disk: approximately 4.8 GB used, 26 GB available.
- Persistent EBS: approximately 19 GB available.
- Available memory before controller startup: approximately 3.0 GiB.

## 7. Limitations

- Complete bootstrap execution on a fresh EC2 instance has not been tested.
- Actual Jenkins controller startup is deferred until data restoration.
- Dynamic agent provisioning and CI/CD workload execution on AWS remain unverified.
- Docker image dependencies are not fully pinned by digest.
- Bootstrap does not implement transactional rollback or concurrent execution locking.
- The systemd oneshot service does not continuously monitor controller health.
- Direct Docker Compose execution can bypass systemd storage protection.
- Runtime resource capacity under concurrent build workloads has not been evaluated.

## 8. Outcome

The Jenkins EC2 infrastructure and runtime environment are prepared for migration.

Docker, persistent storage, controller and agent images, runtime configuration, and protected service management can now be prepared through a single bootstrap command.

The next phase is Jenkins Migration and Restoration.