# Ecommerce Dashboard CI/CD

## 1. Objective

Xây dựng Jenkins CI/CD Pipeline cho ứng dụng Ecommerce Dashboard, từ source code đến triển khai thực tế trên Homelab.

Tập trung tìm hiểu các concept của CI/CD thay vì chỉ thực hành cú pháp Jenkinsfile.
## 2. CI/CD Workflow

Each application has an independent Jenkins Pipeline and can be built, tested, and deployed separately.

```text
              GitHub Repository
                      |
                      v
              [1. Source Checkout]
                      |
                      v
           [2. Install Dependencies]
                      |
                      v
           [3. Code Validation & Test]
                      |
                      v
            [4. Application Build]
                      |
                      v
            [5. Artifact Management]
                      |
                      v
            [6. Docker Image Build]
                      |
                      v
            [7. Push to Registry]
                      |
                      v
               [8. Deployment]
                      |
                      v
               [9. Smoke Test]
```

### Application-specific Build Process

| Stage | Frontend | Backend |
|---|---|---|
| Dependencies | NPM | Maven |
| Validation | Type Check | Compilation |
| Testing | Vitest | JUnit / Integration Test |
| Build Artifact | Static Files (dist/) | JAR File |
| Container Image | Nginx | Java Runtime |
| Deployment | Docker Compose | Docker Compose |

Each pipeline can be triggered manually without rebuilding or redeploying unrelated services.


## 3. System Architecture

### 3.1. Jenkins Infrastructure

```text
                    Jenkins Controller
                            |
                     Job Scheduling
                            |
             +--------------+--------------+
             |                             |
             v                             v
      Frontend Agent                Backend Agent
      Label: frontend               Label: java
    +------------------+          +------------------+
    | Java (Remoting)  |          | Java / JDK       |
    | Git              |          | Git              |
    | Node.js / NPM    |          | Maven            |
    | Docker CLI       |          | Docker CLI       |
    | Compose Plugin   |          | Compose Plugin   |
    | Workspace        |          | Workspace        |
    +------------------+          +------------------+
             |                             |
             |      Docker Socket          |
             +--------------+--------------+
                            |
                            v
                  Host Docker Daemon
```

### 3.2. Independent Jenkins Jobs

```text
                 Jenkins Controller
                         |
         +---------------+---------------+
         |               |               |
         v               v               v
    Dashboard Job    Backend Job      Auth Job
         |               |               |
         v               v               v
    Frontend Agent   Backend Agent   Backend Agent
```

Each job independently checks out the application repository into its own workspace.

Agents provide reusable build environments and are not tied to a specific application.

### 3.3. Build and Deployment Architecture

```text
                  GitHub Repository
                          |
                     Source Checkout
                          |
                          v
                    Jenkins Agent
                  +----------------+
                  | Workspace      |
                  | Build & Test   |
                  | Build Artifact |
                  | Docker CLI     |
                  +----------------+
                          |
                     Build Context
                          |
                          v
                  Host Docker Daemon
                          |
                      Docker Image
                          |
                      Push Image
                          |
                          v
                  Container Registry
                          |
                      Pull Image
                          |
                          v
                   Deployment Target
                       (Homelab)
                          |
                          v
                    Docker Compose
          +---------------+---------------+
          |               |               |
          v               v               v
      Dashboard       Auth Server      Backend
       (Nginx)            |               |
                          +-------+-------+
                                  |
                                  v
                              PostgreSQL
```

### 3.4. Workspace Isolation

- Each agent has its own persistent workspace volume.
- Each Jenkins job uses an independent workspace.
- Source code is checked out directly into the agent workspace.
- Docker CLI communicates with the host Docker daemon through the Docker socket.
- Docker build context is transferred from the agent to the Docker daemon.
- No Docker-in-Docker daemon is required.
- No shared host workspace bind mount is required for standard Docker image builds.

### 3.5. Application Communication

```text
                      Browser
                         |
           +-------------+-------------+
           |             |             |
           v             v             v
       Dashboard     Auth Server     Backend
        (Nginx)          |             |
                         +------+------+
                                |
                                v
                            PostgreSQL
```

The Dashboard serves static frontend files. API requests are sent directly from the browser to the corresponding application services.

## 4. Learning Roadmap

### Phase 1 — Source & Build Environment

- [ ] Jenkins Pipeline fundamentals
- [ ] Declarative Pipeline
- [ ] Agent, Stage, Step
- [ ] Git Checkout
- [ ] Jenkins Credentials
- [ ] Workspace Management
- [ ] Containerized Build Environment

### Phase 2 — Continuous Integration

- [ ] Dependency Installation
- [ ] Dependency Caching
- [ ] Type Checking
- [ ] Unit Testing
- [ ] Test Reports
- [ ] Application Build
- [ ] Artifact Management
- [ ] Archive, Stash and Unstash

### Phase 3 — Container Packaging

- [ ] Docker Build Context
- [ ] Dockerignore
- [ ] Docker Image Build
- [ ] Docker Build Cache
- [ ] Image Tagging
- [ ] Image Versioning
- [ ] Container Registry
- [ ] Registry Credentials

### Phase 4 — Continuous Delivery & Deployment

- [ ] Deployment Environment
- [ ] Environment Configuration
- [ ] Docker Compose Deployment
- [ ] Health Check
- [ ] Smoke Test
- [ ] Deployment Failure Handling
- [ ] Rollback

### Phase 5 — Pipeline Automation

- [ ] Manual Trigger
- [ ] SCM Polling
- [ ] GitHub Webhook
- [ ] Build Parameters
- [ ] Conditional Stages
- [ ] Parallel Stages
- [ ] Post Actions
- [ ] Build Notifications
- [ ] Concurrent Build Management

## 5. Technology Stack

| Component | Technology |
|---|---|
| Source Control | GitHub |
| CI/CD | Jenkins |
| Build Agent | Docker-based Jenkins Agent |
| Frontend | Vue.js, TypeScript, Vite |
| Build Environment | Node.js 22, NPM |
| Runtime | Nginx |
| Containerization | Docker |
| Deployment | Docker Compose |
| Infrastructure | Ubuntu Homelab |
| Container Registry | TBD |

## 6. Scope

Pipeline chỉ chịu trách nhiệm build, test, package và deploy Ecommerce Dashboard.

Auth Server, Backend và PostgreSQL đã được triển khai thủ công và tiếp tục hoạt động độc lập.

Các nội dung ngoài phạm vi hiện tại:

- Backend CI/CD
- Multi-service CI/CD
- Kubernetes Deployment
- HTTPS and Reverse Proxy
- Infrastructure as Code

## 7. Expected Outcome

Sau khi hoàn thành lab, một thay đổi trong source code Dashboard có thể được tự động kiểm thử, build, đóng gói thành Docker image và triển khai lên Homelab.