# Phase 03.02 – Jenkins Infrastructure

**Status:** Completed – infrastructure validation

## 1. Jenkins Controller

- Created a custom Jenkins Controller image based on `jenkins/jenkins:2.580.3-jdk21`.
- Configured plugin installation through `plugins.txt`.
- Deployed the Controller using Docker Compose.
- Persisted Jenkins configuration and build history using a named volume.
- Configured Docker socket access using the host Docker group ID.
- Disabled automatic container restart for the lab environment.
- Set the built-in node executor count to zero to ensure build workloads run exclusively on dedicated Agents.
## 2. Plugin Compatibility

Resolved a runtime compatibility issue between the Docker Plugin dependencies and Apache HttpComponents Client 5.

Pinned the following plugin versions:

| Plugin | Version |
|---|---|
| docker-plugin | 1346.v641c1c0c8f31 |
| docker-java-api | 3.7.1-136.v5d70f77a_c3d6 |
| apache-httpcomponents-client-5-api | 5.6.5-213.v1ccb_35d487e6 |

Verified Docker Cloud connectivity after resolving the dependency conflict.

## 3. Dynamic Agent Provisioning

Configured a Docker Cloud named `Homelab-Docker` using the local Docker Engine.

Created three Docker Agent templates:

| Template | Purpose |
|---|---|
| docker-test | Provisioning and lifecycle validation |
| frontend | Frontend build and testing |
| java | Java application build and testing |

Agents connect to the Controller using the Docker Attach connection method.

## 4. Custom Build Agent Images

Created two reusable Agent Dockerfiles.

### Frontend Agent

- Jenkins Agent with JDK 21
- Node.js 22.24.0
- npm 10.9.9
- Docker CLI 29.10.2
- Docker Compose 5.8.1

### Java Agent

- Jenkins Agent with JDK 21
- Apache Maven 3.9.16
- Docker CLI 29.10.2
- Docker Compose 5.8.1

Both images run as the non-root `jenkins` user with supplementary Docker group membership.

## 5. Persistent Storage

| Volume | Mount destination |
|---|---|
| lacdau-jenkins_jenkins_home | /var/jenkins_home |
| lacdau-jenkins-npm-cache | /home/jenkins/.npm |
| lacdau-jenkins-maven-cache | /home/jenkins/.m2/repository |

Build workspaces are ephemeral, while dependency caches persist independently of Agent containers.

## 6. Validation Results

Successfully validated:

- Docker Cloud connectivity.
- Dynamic Agent creation and connection.
- Frontend and Java build tool availability.
- Docker host access from both Agent types.
- Cache persistence across consecutive builds using different Agent containers.
- Automatic Agent container removal after build completion.
- Persistent volume retention after Agent removal.

Both Frontend and Java validation pipelines completed successfully in consecutive builds.

## 7. Limitations

- Docker Cloud templates are configured manually through the Jenkins UI.
- Docker socket access provides root-equivalent privileges on the host.
- Agent images depend on the host Docker group ID.
- Plugin dependencies are partially pinned and have not undergone a complete security audit.
- Cache persistence has been verified, but build performance has not been benchmarked.
- Application build pipelines and Kubernetes deployment access will be implemented in subsequent phases.

## Maven Cache Improvement

During the first Auth Server CI build, Maven Wrapper failed because `/home/jenkins/.m2` was owned by root, although the mounted `repository` directory was writable.

### Implementation

- Updated `agents/java.Dockerfile` to initialize `/home/jenkins/.m2` with Jenkins user ownership.
- Created a new persistent Docker volume: `lacdau-jenkins-m2-cache`.
- Updated the Java Agent template to mount the entire Maven user directory.

```text
type=volume,source=lacdau-jenkins-m2-cache,target=/home/jenkins/.m2
```

The new volume persists both Maven dependencies and Maven Wrapper distributions.

### Validation

- Auth Server CI build #2 completed successfully.
- Backend CI build #1 completed successfully.
- Maven Wrapper executed without permission errors.
- Backend dependency downloads indicated reuse of shared Maven dependencies.

The previous `lacdau-jenkins-maven-cache` volume is retained but no longer used by the Java Agent template.