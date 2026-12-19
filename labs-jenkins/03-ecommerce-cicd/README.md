# Ecommerce Dashboard CI/CD

> Lab: 03-ecommerce-cicd | Jenkins | Homelab | Completed

## 1. Objective

Xây dựng Jenkins CI/CD Pipeline cho Lacdau Ecommerce Dashboard, từ source code đến triển khai thực tế trên Homelab.

Tập trung hiểu các concept của CI/CD, kiến trúc Jenkins, môi trường build, quản lý artifact và xử lý deployment failure thay vì chỉ thực hành cú pháp Jenkinsfile.

## 2. System Architecture

```mermaid
flowchart TD
    G[GitHub Repository] --> F
    C[Jenkins Controller - 0 executors] --> F[Frontend Agent - 1 executor]
    C --> B[Backend Agent - 1 executor]
    F --- FW[Frontend Workspace]
    B --- BW[Backend Workspace]
    F -->|Docker Socket| D[Host Docker Daemon]
    B -->|Docker Socket| D
    D -->|Push Image| R[Docker Hub]
    F -->|SSH| H[Homelab Deployment]
    R -->|Pull Image| H
    H --> DC[Docker Compose]
    DC --> A[Dashboard - Nginx]
```

- Controller chịu trách nhiệm quản lý và điều phối Pipeline.
- Static Inbound Agents kết nối Controller qua WebSocket.
- Mỗi Agent có toolchain và workspace volume riêng.
- Các Agent sử dụng chung Docker daemon của Host (DooD).
- Frontend Agent thực hiện CI/CD cho Dashboard.
- Backend Agent đã được chuẩn bị và kiểm chứng toolchain, chưa triển khai Backend Pipeline.

## 3. CI/CD Workflow

```mermaid
flowchart TD
    A[Manual Trigger] --> B[Source Checkout]
    B --> C[Install Dependencies]
    C --> D[Generate Types]
    D --> E[Type Check]
    E --> F[Unit Test]
    F --> G[Application Build]
    G --> H[Archive Artifacts]
    H --> I[Build Docker Image]
    I --> J[Push to Docker Hub]
    J --> K{Homelab Mode?}
    K -->|No| L[Finish]
    K -->|Yes| M[SSH Deployment]
    M --> N[Healthcheck & Smoke Test]
    N -->|Success| O[Persist Version]
    N -->|Failure| P[Automatic Rollback]
    P --> Q[Verify Recovery]
    Q --> R[Report Deployment Failure]
```

Pipeline sử dụng Jenkinsfile được lưu trong application repository. Build được trigger thủ công; các bước CI/CD tiếp theo được thực thi tự động.

Dashboard được triển khai độc lập, không rebuild hoặc redeploy Auth Server, Backend và PostgreSQL.

## 4. Knowledge Summary

| Topic | Concepts |
|---|---|
| Jenkins Architecture | Controller, Node, Agent, Executor, Label, Remoting |
| Agent Management | Static Inbound Agent, WebSocket, Custom Agent Image |
| Pipeline | Job, Build, Declarative Pipeline, Stage, Step |
| Scheduling | Agent allocation, stage-level agent, executor |
| Workspace | Workspace isolation, persistent volume, clean checkout |
| Source Control | Pipeline from SCM, Git checkout, SSH deploy key |
| Credentials | Credential binding, SSH private key, registry token |
| Build Environment | Multi-stage Dockerfile, toolchain, PATH, ENTRYPOINT |
| Continuous Integration | npm ci, generated types, type checking, unit testing |
| Test Reporting | JUnit XML, post actions |
| Artifact Management | Archive artifacts, fingerprint |
| Pipeline Configuration | Parameters, environment variables, conditional stages |
| Docker Integration | DooD, socket permission, client-server architecture |
| Container Packaging | Build context, .dockerignore, runtime image |
| Image Management | Versioned tags, image ID, digest, registry |
| Continuous Delivery | SSH remote execution, host key verification |
| Deployment | Docker Compose, image pull, container recreation |
| Verification | Healthcheck, smoke test, retry, timeout |
| Failure Handling | Bash exit status, failure boundary, error propagation |
| Rollback | Last Known Good Version, recovery verification |
| Failure Injection | Broken image, runtime failure, automatic recovery |

## 5. Key Lessons

- Controller điều phối công việc; Agent thực thi build.
- Agent là môi trường build có thể tái sử dụng cho nhiều Job.
- Workspace isolation không đồng nghĩa Docker daemon isolation.
- Docker build context và Docker bind mount được xử lý khác nhau.
- Artifact, Container Image và Running Container là các trạng thái khác nhau của application.
- Image tag không đảm bảo image content bất biến.
- Build thành công không đảm bảo deployment thành công.
- Container running không đồng nghĩa application healthy.
- Chỉ persist deployment version sau khi verification thành công.
- Rollback thành công không đồng nghĩa deployment thành công.
- Failure Handling cần được kiểm chứng bằng Failure Injection thực tế.

## 6. Technology Stack

| Component | Technology |
|---|---|
| Source Control | GitHub |
| CI/CD | Jenkins |
| Build Agents | Docker-based Static Inbound Agents |
| Frontend | Vue.js, TypeScript, Vite |
| Frontend Toolchain | Node.js 22, NPM, Vitest |
| Backend Toolchain | Java 21, Maven |
| Dashboard Runtime | Nginx |
| Containerization | Docker |
| Container Registry | Docker Hub |
| Deployment | SSH, Bash, Docker Compose |
| Infrastructure | Ubuntu 24.04 Homelab |

## 7. Documentation

| Document | Nội dung |
|---|---|
| [01 — Infrastructure](docs/01-infrastructure.md) | Controller, Agent, toolchain, workspace và scheduling |
| [02 — Continuous Integration](docs/02-continuous-integration.md) | Checkout, testing, build, artifact và container packaging |
| [03 — Continuous Delivery](docs/03-continuous-delivery.md) | Credentials, SSH, deployment và verification |
| [04 — Rollback](docs/04-rollback.md) | Failure handling, automatic rollback và failure injection |

Các tài liệu ghi lại quá trình thực hành, concept, vấn đề đã gặp, giải pháp và kết quả kiểm chứng.

## 8. Reference Implementation

| Path | Responsibility |
|---|---|
| `compose.yaml` | Jenkins infrastructure |
| `agents/frontend/Dockerfile` | Frontend build environment |
| `agents/backend/Dockerfile` | Backend build environment |
| `pipelines/` | Jenkins Pipeline definitions |
| `frontend/` | Dashboard packaging configuration |
| `deployment/` | Runtime configuration và deployment script |
| `ssh/` | SSH host verification |
| `docs/` | Learning notes |

Repository này lưu cấu hình và implementation snapshot phục vụ học tập. Application source code nằm trong private repository riêng.

## 9. Actual Results

- [x] Jenkins Controller và hai Static Inbound Agents hoạt động.
- [x] Workspace isolation và Docker daemon sharing được kiểm chứng.
- [x] Jenkins checkout private GitHub repository.
- [x] Generate Types và Type Check thành công.
- [x] Unit Test: 6/6 passed.
- [x] JUnit Test Report và Artifact Archive.
- [x] Docker Image Build và Push lên Docker Hub.
- [x] SSH Deployment từ Jenkins đến Homelab.
- [x] Healthcheck và HTTP Smoke Test.
- [x] Automatic Rollback khi deployment thất bại.
- [x] Failure Injection bằng broken container image.
- [x] Khôi phục previous image và persisted version.
- [x] Deployment Script trả về exit code 1 dù rollback thành công.

## 10. Scope and Limitations

Lab hoàn thành CI/CD cho Dashboard trong môi trường Homelab.

Các nội dung chưa triển khai hoặc chưa kiểm chứng đầy đủ:

- Backend và Auth CI/CD.
- GitHub Webhook và SCM Polling.
- Dependency Caching, Stash/Unstash và Parallel Stages.
- Build Notifications.
- Full Jenkins Pipeline Failure Injection.
- Deployment-level Locking và Crash Recovery.
- Zero Downtime Deployment.
- HTTPS và Production Security Hardening.
- Kubernetes Deployment.

Automatic Rollback được kiểm chứng bằng cách chạy Deployment Script trực tiếp trên Homelab. Lab chưa phải một production-grade CI/CD platform.

## 11. Conclusion

Lab đã xây dựng và kiểm chứng luồng CI/CD hoàn chỉnh cho Dashboard, từ source checkout đến runtime deployment và recovery.

Các kiến thức thu được có thể tái sử dụng khi xây dựng CI/CD Pipeline cho những ứng dụng và deployment environment khác.