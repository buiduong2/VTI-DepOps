# 03 — Continuous Delivery & Deployment with Jenkins

## 1. Objectives

Mục tiêu của phần này là xây dựng quy trình triển khai ứng dụng tự động từ Jenkins đến Deployment Environment, đồng thời hiểu cách quản lý cấu hình, xác thực, trạng thái và kiểm chứng kết quả triển khai.

Các kiến thức chính:

- Continuous Delivery và Continuous Deployment.
- Build Environment và Runtime Environment.
- Deployment Architecture.
- Push-based và Pull-based Deployment.
- SSH Remote Execution.
- SSH Authentication.
- SSH Host Key Verification.
- Jenkins Credentials Binding.
- Deployment Script.
- Environment Configuration.
- Selective Deployment.
- Deployment State Management.
- Container Healthcheck.
- Application Readiness.
- Smoke Testing.
- Idempotency.
- Deployment Timeout.
- Deployment Concurrency.
- Failure Handling.

Trong Lab này, Deployment Environment sử dụng Docker Compose trên Homelab.

Các nguyên tắc triển khai có thể được áp dụng cho Kubernetes, Helm hoặc các Deployment Platform khác.

---

## 2. Continuous Delivery and Continuous Deployment

### 2.1. Continuous Integration

Continuous Integration (CI) tập trung vào việc tích hợp, kiểm tra và build Source Code.

Output của CI trong Lab:

```text
Versioned Container Image
        ↓
Container Registry
```

Ví dụ:

```text
duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

Container Image đã vượt qua các Quality Gate hiện có và sẵn sàng được triển khai.

### 2.2. Continuous Delivery

Continuous Delivery là phương pháp đảm bảo ứng dụng luôn ở trạng thái có thể triển khai thông qua một quy trình được tự động hóa.

Việc đưa phiên bản mới vào một môi trường cụ thể vẫn có thể yêu cầu Manual Approval.

```mermaid
flowchart LR
    A[Source Code] --> B[CI Pipeline]
    B --> C[Deployable Artifact]
    C --> D[Manual Approval]
    D --> E[Deployment]
```

### 2.3. Continuous Deployment

Continuous Deployment tự động triển khai những thay đổi đã vượt qua các Quality Gate mà không cần Manual Approval riêng cho mỗi lần Deployment.

```mermaid
flowchart LR
    A[Source Code] --> B[CI Pipeline]
    B --> C[Deployable Artifact]
    C --> D[Automatic Deployment]
    D --> E[Runtime Environment]
```

### 2.4. Current Lab Scope

Pipeline trong Lab được khởi chạy thủ công bằng Jenkins Build with Parameters.

Sau khi Pipeline bắt đầu:

- Source Code được checkout.
- Dependencies được cài đặt.
- Code được kiểm tra.
- Unit Test được thực thi.
- Application được build.
- Container Image được tạo và push.
- Homelab Deployment được thực hiện tự động nếu Build Mode phù hợp.

Do đó, Lab đã triển khai Automated Deployment Workflow nhưng chưa hoàn thiện Continuous Deployment theo nghĩa mọi Source Code Change hợp lệ đều tự động được triển khai.

GitHub Webhook, SCM Polling và các Trigger khác chưa được cấu hình.

---

## 3. Deployment Architecture

### 3.1. Build Environment

Build Environment chịu trách nhiệm chuyển Source Code thành Deployable Artifact.

Trong Lab, Build Environment bao gồm:

- Jenkins Controller.
- Frontend Agent.
- Git.
- Node.js.
- NPM.
- Docker CLI.
- Docker Engine.
- Jenkins Credentials.

Build Environment cần Application Source Code và Build Toolchain.

### 3.2. Runtime Environment

Runtime Environment chịu trách nhiệm chạy ứng dụng và phục vụ người dùng.

Trong Lab, Runtime Environment bao gồm:

- Homelab Host.
- Docker Engine.
- Docker Compose.
- Application Containers.
- Runtime Configuration.
- Persistent Volumes.
- Container Networks.

Runtime Environment không cần Node.js hoặc NPM để chạy Dashboard đã được đóng gói thành Nginx Image.

### 3.3. Overall Architecture

```mermaid
flowchart TD
    G[GitHub Repository]

    subgraph CI["Jenkins Build Environment"]
        C[Jenkins Controller]
        A[Frontend Agent]
        C -->|Schedule and Coordinate| A
    end

    G -->|Checkout| A
    A -->|Build and Push| R[Docker Hub]

    subgraph Runtime["Homelab Runtime Environment"]
        S[SSH Server]
        DS[Deployment Script]
        DC[Docker Compose]
        D[Dashboard Container]
        S --> DS
        DS --> DC
        DC --> D
    end

    A -->|SSH Remote Execution| S
    R -->|Pull Image| DC
    U[Browser] --> D
```

### 3.4. Physical vs Logical Separation

Trong Lab, Jenkins Agent và Runtime Environment nằm trên cùng một Homelab Host.

Chúng cũng sử dụng chung Docker Engine thông qua Docker-out-of-Docker.

Tuy nhiên, Workflow được thiết kế với sự phân tách về trách nhiệm:

| Build Environment | Runtime Environment |
|---|---|
| Checkout Source Code | Pull Container Image |
| Install Dependencies | Load Runtime Configuration |
| Execute Tests | Start Application |
| Build Artifact | Verify Application Health |
| Push Image | Serve Application Traffic |

Jenkins Agent không sử dụng Application Runtime Directory làm Build Workspace.

Deployment Host không sử dụng Jenkins Workspace làm nơi quản lý Runtime Configuration.

Đây là Logical Separation, không phải Physical Separation hoặc Security Isolation hoàn chỉnh.

Việc sử dụng chung Docker Socket khiến Agent vẫn có khả năng tác động trực tiếp đến Docker Resources trên Homelab.

---

## 4. Push-based vs Pull-based Deployment

### 4.1. Push-based Deployment

Trong Push-based Deployment, CI/CD System chủ động yêu cầu Runtime Environment triển khai phiên bản mới.

Ví dụ:

```text
Jenkins
    ↓
SSH Remote Command
    ↓
Deployment Host
    ↓
Docker Compose
```

Hoặc:

```text
Jenkins
    ↓
Kubernetes API
    ↓
Kubernetes Cluster
```

CI/CD System cần quyền thực hiện Deployment trên môi trường đích.

### 4.2. Pull-based Deployment

Trong Pull-based Deployment, một Deployment Controller tại môi trường đích theo dõi Desired State và chủ động đồng bộ hệ thống.

Ví dụ:

```text
Jenkins
    ↓
Update Git Repository
    ↓
GitOps Controller
    ↓
Kubernetes Cluster
```

Các công cụ như Argo CD và Flux thường được sử dụng cho GitOps Workflow.

### 4.3. Current Lab Approach

Lab sử dụng Push-based Deployment thông qua SSH.

Jenkins chủ động gọi Deployment Script trên Homelab.

Mặc dù Deployment Host thực hiện `docker compose pull` để tải Image, kiến trúc điều phối Deployment vẫn là Push-based.

Cần phân biệt:

- Pull Container Image: thao tác tải Image từ Registry.
- Pull-based Deployment: mô hình điều phối và đồng bộ Desired State.

Hai khái niệm này không giống nhau.

---

## 5. Deployment Host

### 5.1. Deployment Directory

Runtime Configuration của ứng dụng được quản lý tại:

```text
/home/duong/workspace/project-2024/shop/
```

Cấu trúc liên quan:

```text
shop/
├── docker-compose.yaml
├── .env
├── envs/
├── database/
└── scripts/
    └── deploy-dashboard.sh
```

Jenkins Workspace nằm tại:

```text
/home/jenkins/agent/workspace/lacdau-dashboard/
```

Hai Directory phục vụ hai mục đích khác nhau.

### 5.2. Deployment Directory Responsibilities

Deployment Directory chứa:

- Docker Compose Configuration.
- Runtime Environment Configuration.
- Deployment Scripts.
- Deployment Version.
- Các tài nguyên cần thiết để khởi động ứng dụng.

Không cần chứa toàn bộ Source Code nếu ứng dụng đã được đóng gói thành Container Image.

Trong Lab, Deployment Directory vẫn nằm trong Git Repository của ứng dụng để thuận tiện quản lý cấu hình.

### 5.3. Deployment Configuration Updates

Jenkins Deployment Stage chỉ yêu cầu Host triển khai Container Image mới.

Pipeline không tự động thực hiện `git pull` trên Deployment Host.

Do đó, nếu thay đổi:

- Docker Compose Configuration.
- Deployment Script.
- Runtime Environment Configuration.

Các thay đổi đó cần được đồng bộ đến Deployment Host trước khi Pipeline sử dụng chúng.

Đây là một hạn chế của Workflow hiện tại.

Trong hệ thống lớn hơn, Deployment Configuration có thể được quản lý thông qua Infrastructure as Code, Configuration Management hoặc GitOps.

---

## 6. SSH Remote Execution

### 6.1. Why SSH?

Jenkins cần một cơ chế để yêu cầu Deployment Host thực hiện các thao tác triển khai.

SSH cung cấp:

- Remote Authentication.
- Encrypted Communication.
- Remote Command Execution.
- File Transfer nếu cần thiết.

Trong Lab, SSH được sử dụng để gọi Deployment Script trên Homelab.

### 6.2. Local vs Remote Command

```bash
docker compose up -d dashboard
```

Command trên chạy trong Execution Environment hiện tại.

Trong khi đó:

```bash
ssh duong@homelab.local \
    'docker compose version'
```

Command `docker compose version` được thực thi trên Remote Host.

SSH Client và Remote Process là hai Execution Context khác nhau.

### 6.3. Remote Working Directory

Remote Command không tự động sử dụng Jenkins Workspace hoặc Working Directory hiện tại của SSH Client.

Do đó, cần chỉ định Deployment Directory:

```bash
ssh duong@homelab.local \
    'cd /home/duong/workspace/project-2024/shop && docker compose ps'
```

Toán tử `&&` đảm bảo Command tiếp theo chỉ chạy nếu `cd` thành công.

Điều này tránh việc thực thi Docker Compose trong Directory không mong muốn.

### 6.4. Remote Exit Code

SSH Client thường trả về Exit Code của Remote Command.

Ví dụ:

```bash
ssh duong@homelab.local 'exit 1'

echo $?
```

Kết quả:

```text
1
```

Nếu SSH Connection hoặc Authentication thất bại, SSH thường trả về Exit Code `255`.

Jenkins có thể sử dụng Exit Code của SSH Command để xác định Deployment thành công hay thất bại.

Đây là cơ chế quan trọng cho Automatic Rollback và Failure Reporting.

---

## 7. Docker Networking and Host Access

### 7.1. localhost inside a Container

Bên trong Frontend Agent Container:

```text
localhost
127.0.0.1
```

đại diện cho Network Namespace của chính Container đó.

Chúng không mặc định đại diện cho Homelab Host.

Do đó, không thể sử dụng:

```bash
ssh duong@localhost
```

để kết nối đến SSH Server của Host, trừ khi có cấu hình mạng đặc biệt.

### 7.2. Host Gateway

Frontend Agent được bổ sung cấu hình:

```yaml
services:
  frontend-agent:
    extra_hosts:
      - "host.docker.internal:host-gateway"
```

Docker thêm Hostname Mapping vào Container.

Frontend Agent có thể sử dụng:

```text
host.docker.internal
```

để truy cập Host Gateway.

Trong Lab, Hostname này được resolve thành:

```text
172.17.0.1
```

Địa chỉ thực tế có thể khác giữa các Docker Environment.

### 7.3. Verification

```bash
docker compose exec frontend-agent \
    getent hosts host.docker.internal
```

Kiểm tra SSH Server:

```bash
docker compose exec frontend-agent \
    ssh-keyscan -T 5 -t ed25519 host.docker.internal
```

`ssh-keyscan` chỉ lấy Public Host Key từ SSH Server.

Nó không tự xác minh Server Identity và không kiểm tra User Authentication.

### 7.4. Network Architecture

```mermaid
flowchart LR
    A[Frontend Agent Container]
    A -->|SSH TCP 22| G[Docker Host Gateway]
    G --> S[Homelab SSH Server]
    S --> P[Deployment Process]
```

Frontend Agent không cần sử dụng Public IP của Homelab để thực hiện Deployment.

---

## 8. SSH Authentication

### 8.1. Password vs Public Key Authentication

SSH hỗ trợ nhiều Authentication Mechanism.

Đối với CI/CD, Public Key Authentication thường phù hợp hơn Password Authentication vì:

- Không cần nhập Password thủ công.
- Có thể tạo Key riêng cho Automation.
- Có thể thu hồi từng Key độc lập.
- Có thể giới hạn quyền của Deployment User.

### 8.2. Separate SSH Keys

Lab sử dụng các SSH Key khác nhau cho các trách nhiệm khác nhau.

| SSH Key | Responsibility |
|---|---|
| Host GitHub Deploy Key | Host checkout Application Repository |
| Jenkins GitHub Deploy Key | Jenkins checkout Source Code |
| Jenkins Homelab Deploy Key | Jenkins thực hiện Remote Deployment |

Không tái sử dụng cùng một Private Key cho mọi hệ thống.

### 8.3. Generate Deployment Key

Trên Homelab:

```bash
ssh-keygen \
    -t ed25519 \
    -C "jenkins-homelab-deploy" \
    -f ~/.ssh/jenkins-homelab-deploy
```

Output:

```text
~/.ssh/jenkins-homelab-deploy
~/.ssh/jenkins-homelab-deploy.pub
```

Private Key:

```text
jenkins-homelab-deploy
```

Public Key:

```text
jenkins-homelab-deploy.pub
```

Private Key không được commit vào Git Repository.

### 8.4. Authorize Deployment Key

```bash
chmod 700 ~/.ssh

cat ~/.ssh/jenkins-homelab-deploy.pub \
    >> ~/.ssh/authorized_keys

chmod 600 ~/.ssh/authorized_keys
```

`authorized_keys` xác định các Public Key được phép xác thực vào User Account tương ứng.

### 8.5. Test Authentication

```bash
ssh \
    -i ~/.ssh/jenkins-homelab-deploy \
    -o IdentitiesOnly=yes \
    -o BatchMode=yes \
    -o StrictHostKeyChecking=yes \
    duong@192.168.0.110 \
    'whoami && hostname'
```

Kết quả đã kiểm chứng:

```text
duong
homelab
```

Host Key cần được xác minh và lưu trước khi sử dụng Strict Host Key Checking.

### 8.6. Security Limitations

Lab sử dụng User Account `duong` để thực hiện Deployment.

Account này có quyền thao tác Docker Engine và các tài nguyên khác trên Homelab.

Trong Production Environment, nên cân nhắc:

- Dedicated Deployment User.
- Least Privilege.
- Restricted SSH Commands.
- Credential Rotation.
- Audit Logging.
- Network Access Restrictions.

Quyền sử dụng Docker Engine cũng cần được xem xét riêng vì thường có thể dẫn đến quyền kiểm soát Host ở mức rất cao.

---

## 9. SSH Host Key Verification

### 9.1. Two Independent Authentication Directions

SSH cần giải quyết hai vấn đề:

1. Server xác minh Client có quyền truy cập.
2. Client xác minh Server là hệ thống mà nó mong muốn kết nối.

```mermaid
flowchart LR
    A[Jenkins SSH Client]
    B[Homelab SSH Server]
    A -->|Client Key Authentication| B
    B -->|Server Host Key Verification| A
```

Client Authentication sử dụng Deployment Key.

Server Identity Verification sử dụng SSH Host Key.

### 9.2. authorized_keys vs known_hosts

| File | Location | Responsibility |
|---|---|---|
| `authorized_keys` | SSH Server | Xác định Client Keys được phép truy cập |
| `known_hosts` | SSH Client | Xác định Server Host Keys được tin cậy |

Hai File này không thay thế cho nhau.

### 9.3. Host Key Verification Failure

Trong quá trình thực hành, SSH Connection ban đầu thất bại với lỗi:

```text
Host key verification failed
```

Điều này không đồng nghĩa với việc Private Key không hợp lệ.

SSH Client chưa có đủ thông tin tin cậy về Server Identity.

### 9.4. Obtain Trusted Host Public Key

Homelab SSH Server có Public Host Key:

```text
/etc/ssh/ssh_host_ed25519_key.pub
```

Do chúng ta có quyền truy cập trực tiếp vào Homelab, có thể lấy Public Host Key từ File này thay vì tin tưởng một Host Key chưa được xác minh qua Network.

Tạo File dành cho Frontend Agent:

```bash
mkdir -p ssh

awk '{
    print "host.docker.internal", $1, $2
}' /etc/ssh/ssh_host_ed25519_key.pub \
    > ssh/known_hosts
```

### 9.5. Mount Known Hosts

```yaml
services:
  frontend-agent:
    volumes:
      - ./ssh/known_hosts:/etc/ssh/ssh_known_hosts:ro
```

File được mount Read-only vào Frontend Agent.

Đây là System-wide Known Hosts File của OpenSSH.

Kiểm tra:

```bash
docker compose exec frontend-agent \
    ssh-keygen \
        -F host.docker.internal \
        -f /etc/ssh/ssh_known_hosts
```

### 9.6. Strict Host Key Checking

```bash
-o StrictHostKeyChecking=yes
```

SSH Client chỉ chấp nhận Server Host Key phù hợp với Trusted Host Key đã được cấu hình.

Không sử dụng:

```bash
-o StrictHostKeyChecking=no
```

chỉ để bỏ qua lỗi Authentication trong CI/CD.

Việc vô hiệu hóa Host Key Verification có thể khiến SSH Client kết nối đến Server không mong muốn.

### 9.7. Host Key Rotation

Nếu Homelab được cài đặt lại hoặc SSH Host Key thay đổi, Frontend Agent có thể từ chối kết nối.

Cần:

- Xác minh nguyên nhân Host Key thay đổi.
- Kiểm tra Host Key mới qua nguồn tin cậy.
- Cập nhật `ssh/known_hosts`.
- Kiểm tra lại SSH Connection.

Không tự động tin tưởng mọi Host Key mới.

---

## 10. Jenkins SSH Credentials

### 10.1. Credential Configuration

Tạo Credential trong Jenkins:

```text
Kind: SSH Username with private key
ID: homelab-deploy-ssh
Username: duong
Scope: Global
Private Key: Jenkins Homelab Deployment Private Key
```

Credential được lưu trong Jenkins Credentials Store.

Không đưa Private Key trực tiếp vào Jenkinsfile hoặc Docker Image.

### 10.2. Credential Binding

```groovy
withCredentials([
    sshUserPrivateKey(
        credentialsId: 'homelab-deploy-ssh',
        keyFileVariable: 'SSH_KEY',
        usernameVariable: 'SSH_USER'
    )
]) {
    // Deployment steps
}
```

Jenkins cung cấp:

```text
SSH_KEY
SSH_USER
```

`SSH_KEY` chứa đường dẫn đến Temporary Private Key File.

`SSH_USER` chứa Username được cấu hình trong Credential.

Không nên nhầm `SSH_KEY` là nội dung trực tiếp của Private Key.

### 10.3. Credential Scope

Credential Binding chỉ được cung cấp trong phạm vi `withCredentials` Block.

Jenkins quản lý Temporary Credential File và thực hiện Cleanup khi Binding kết thúc theo luồng thông thường.

Tuy nhiên:

- Không in nội dung Private Key.
- Không archive Credential File.
- Không copy Credential vào Build Artifact.
- Không cho Untrusted Pipeline truy cập Deployment Credential.

Jenkins Credential Masking không phải Security Boundary tuyệt đối.

### 10.4. Credential Responsibilities

| Credential ID | Responsibility |
|---|---|
| `lacdau-github-ssh` | Checkout Private Git Repository |
| `dockerhub-credentials` | Push Container Image |
| `homelab-deploy-ssh` | Execute Remote Deployment |

Mỗi Credential có một trách nhiệm riêng.

Điều này giúp quản lý, thay đổi và thu hồi quyền truy cập dễ dàng hơn.

---

## 11. Deployment Verification Pipeline

Trước khi tích hợp Deployment vào Application Pipeline, cần kiểm chứng SSH Connection độc lập.

Job:

```text
deployment-verification
```

Reference Implementation:

```text
pipelines/deployment-verification.Jenkinsfile
```

Pipeline minh họa:

```groovy
pipeline {
    agent { label 'frontend' }

    stages {
        stage('Verify SSH Deployment') {
            steps {
                withCredentials([
                    sshUserPrivateKey(
                        credentialsId: 'homelab-deploy-ssh',
                        keyFileVariable: 'SSH_KEY',
                        usernameVariable: 'SSH_USER'
                    )
                ]) {
                    sh '''
                        ssh -i "$SSH_KEY" \
                            -o IdentitiesOnly=yes \
                            -o BatchMode=yes \
                            -o StrictHostKeyChecking=yes \
                            -o ConnectTimeout=10 \
                            "$SSH_USER@host.docker.internal" \
                            '
                                set -e

                                whoami
                                hostname

                                cd /home/duong/workspace/project-2024/shop

                                pwd

                                test -x scripts/deploy-dashboard.sh

                                docker compose version

                                docker compose ps -a
                            '
                    '''
                }
            }
        }
    }
}
```

### Verification Results

Các điều kiện đã được kiểm chứng:

- Frontend Agent resolve được Host Gateway.
- SSH Server có thể truy cập.
- Server Host Key hợp lệ.
- Deployment Private Key có thể xác thực.
- Remote Command chạy dưới User `duong`.
- Deployment Directory tồn tại.
- Deployment Script có quyền thực thi.
- Remote User có quyền sử dụng Docker Compose.

### Why Separate Verification?

Việc kiểm thử từng Infrastructure Component độc lập giúp giảm phạm vi Troubleshooting.

Nếu tích hợp tất cả ngay vào Application Pipeline, Deployment Failure có thể đến từ nhiều nguyên nhân:

- Application Build.
- Container Registry.
- Network.
- SSH Authentication.
- Host Key Verification.
- Deployment Script.
- Runtime Configuration.

Verification Job giúp loại bỏ các nguyên nhân không liên quan trước khi kiểm thử Deployment thực tế.

---

## 12. Runtime Configuration

### 12.1. Docker Compose

Docker Compose quản lý Runtime Services của ứng dụng.

Kiến trúc Runtime trong Lab:

```mermaid
flowchart TD
    U[Browser]
    D[Dashboard - Nginx]
    A[Auth Server]
    B[Backend]
    DB[PostgreSQL]

    U -->|5173| D
    U -->|8081| A
    U -->|8082| B
    B --> A
    A --> DB
    B --> DB
```

Dashboard là Static Frontend Application.

Sau khi Browser tải JavaScript Bundle từ Nginx, Browser gửi API Requests trực tiếp đến Auth Server và Backend.

Nginx trong Lab không đóng vai trò Reverse Proxy cho toàn bộ Backend API.

### 12.2. Runtime Service Responsibilities

| Service | Responsibility |
|---|---|
| Dashboard | Serve Static Frontend Files |
| Auth | Authentication and Authorization |
| Backend | Business Logic and APIs |
| PostgreSQL | Persistent Data Storage |

Lab chỉ tự động triển khai Dashboard.

Auth, Backend và PostgreSQL được giữ nguyên khi Dashboard được cập nhật.

### 12.3. Configuration Separation

Deployment Configuration và Application Source Code có vòng đời khác nhau.

Ví dụ:

- Image Version có thể thay đổi sau mỗi Build.
- Database Configuration có thể giữ nguyên.
- Port Mapping có thể giữ nguyên.
- Persistent Volume không cần được tạo lại.
- Application Source Code không cần checkout lại trên Runtime Host.

---

## 13. Parameterized Container Image

### 13.1. Hardcoded Image

Ví dụ:

```yaml
services:
  dashboard:
    image: lacdau-dashboard:homelab
```

Cấu hình này yêu cầu chỉnh sửa Compose File nếu muốn thay đổi Image Reference, hoặc sử dụng lại một Mutable Tag.

Điều đó làm giảm khả năng truy xuất phiên bản đang chạy.

### 13.2. Parameterized Image

Lab sử dụng:

```yaml
services:
  dashboard:
    image: ${DASHBOARD_IMAGE:?DASHBOARD_IMAGE is required}
```

Image Reference được truyền từ Environment Configuration.

Ví dụ:

```dotenv
DASHBOARD_IMAGE=duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

Cú pháp:

```text
${VARIABLE:?ERROR_MESSAGE}
```

yêu cầu Variable phải có giá trị khác rỗng.

Nếu Variable không tồn tại hoặc rỗng, Docker Compose báo lỗi trong quá trình Configuration Interpolation.

### 13.3. Benefits

- Không cần sửa Compose File sau mỗi Build.
- Dễ thay đổi Deployment Version.
- Dễ truy xuất Image đang được cấu hình.
- Hỗ trợ Automatic Rollback.
- Tách Deployment State khỏi Static Runtime Configuration.

---

## 14. Docker Compose Environment Variables

### 14.1. Compose Interpolation

Docker Compose có thể sử dụng Environment Variables để thay thế giá trị trong Compose File.

```yaml
image: ${DASHBOARD_IMAGE}
```

Đây là Configuration Interpolation.

Variable này không tự động được truyền vào Container Environment.

### 14.2. Container Environment

Muốn truyền Environment Variables vào Container, có thể sử dụng:

```yaml
environment:
  SERVER_PORT: 8080
```

Hoặc:

```yaml
env_file:
  - ./envs/backend.env
```

Compose Interpolation và Container Environment là hai cơ chế khác nhau.

### 14.3. .env File

File `.env` trong Deployment Directory chứa Image Reference:

```dotenv
DASHBOARD_IMAGE=duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

Docker Compose có thể tự động đọc `.env` để thực hiện Interpolation theo quy tắc tìm Environment File của Compose.

Trong Lab, Command được thực thi từ Deployment Directory nên `.env` được tìm thấy tại vị trí mong muốn.

### 14.4. Environment Override

Shell Environment Variable có thể override giá trị trong `.env` khi Docker Compose thực hiện Interpolation.

Ví dụ:

```bash
DASHBOARD_IMAGE="repository:new-version" \
    docker compose pull dashboard
```

Giá trị trên chỉ được cung cấp cho Command tương ứng.

Nó không tự động chỉnh sửa File `.env`.

### 14.5. Command-scoped Environment Variable

So sánh:

```bash
export DASHBOARD_IMAGE="repository:new-version"

docker compose pull dashboard
```

Với:

```bash
DASHBOARD_IMAGE="repository:new-version" \
    docker compose pull dashboard
```

Cách thứ nhất export Variable vào Environment của Shell hiện tại và các Child Processes tiếp theo.

Cách thứ hai chỉ cung cấp Variable cho Command cụ thể.

Deployment Script sử dụng Command-scoped Environment Variable để giảm Global State và tránh vô tình sử dụng Image Reference không phù hợp.

---

## 15. Deployment State Management

### 15.1. Desired State

Desired State mô tả trạng thái mà hệ thống được cấu hình để đạt tới.

Trong Lab:

```dotenv
DASHBOARD_IMAGE=duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

File `.env` cùng với Compose Configuration xác định Image mà Docker Compose sẽ sử dụng trong lần triển khai tiếp theo.

### 15.2. Actual State

Actual State là trạng thái thực tế của Runtime Environment.

Kiểm tra:

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{.Config.Image}}'
```

Ví dụ:

```text
duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

### 15.3. Target State

Target State là phiên bản mà Deployment Process đang cố gắng triển khai.

Ví dụ:

```text
duongbd1997/lacdau-dashboard:homelab-14-abcdef0
```

Target State có thể chưa trở thành Desired State được lưu lâu dài nếu Deployment chưa được xác nhận thành công.

### 15.4. State Consistency

Trong quá trình triển khai, các trạng thái có thể tạm thời khác nhau.

| Phase | Persisted Version | Running Version |
|---|---|---|
| Before Deployment | Version A | Version A |
| During Deployment | Version A | Version B |
| Deployment Verified | Version A | Version B |
| Version Persisted | Version B | Version B |

Chỉ cập nhật Persisted Version sau khi phiên bản mới vượt qua các bước kiểm tra.

Nếu Deployment thất bại, cần khôi phục phiên bản trước và đảm bảo trạng thái nhất quán.

### 15.5. State Drift

State Drift xảy ra khi Runtime State không còn phù hợp với Configuration State.

Ví dụ:

```text
.env: Version A
Running Container: Version B
```

Điều này đã từng xảy ra trong Lab khi Container mới khởi động nhưng Smoke Test thất bại trước khi Deployment Version được lưu.

Nếu tiếp tục chạy Docker Compose với Configuration cũ, hệ thống có thể quay về Version A ngoài ý muốn.

### 15.6. Kubernetes Comparison

Kubernetes sử dụng Declarative Desired State và Controllers để liên tục đưa Actual State về gần Desired State.

Docker Compose không mặc định cung cấp một Continuous Reconciliation Controller tương đương Kubernetes Deployment Controller.

Trong Lab, Deployment Script chịu trách nhiệm điều phối việc cập nhật và kiểm tra trạng thái.

---

## 16. Deployment Script

### 16.1. Why a Separate Script?

Thay vì đưa toàn bộ Deployment Logic vào Jenkinsfile, Lab sử dụng:

```text
scripts/deploy-dashboard.sh
```

Jenkins chỉ chịu trách nhiệm gọi Script.

Deployment Script chịu trách nhiệm:

- Validate Deployment Input.
- Determine Current Version.
- Pull Target Image.
- Update Runtime Container.
- Wait for Application Health.
- Execute Smoke Test.
- Persist Deployment Version.
- Handle Deployment Failure.
- Perform Rollback.

### 16.2. Responsibility Separation

```mermaid
flowchart TD
    A[Jenkins Pipeline]
    A -->|Image Tag| B[SSH Remote Execution]
    B --> C[Deployment Script]
    C --> D[Docker Compose]
    C --> E[Health Verification]
    C --> F[Deployment State Management]
```

Jenkinsfile không cần biết mọi chi tiết của Runtime Deployment.

Deployment Script có thể được gọi từ:

- Jenkins.
- Manual Shell.
- Một CI/CD System khác.
- Một Automation Tool khác.

### 16.3. Benefits

- Giảm độ phức tạp của Jenkinsfile.
- Tái sử dụng Deployment Logic.
- Kiểm thử Deployment độc lập với CI.
- Giảm sự phụ thuộc vào Jenkins.
- Dễ bảo trì và Troubleshooting.

### 16.4. Reference Implementation

Bản Deployment Script đã được kiểm chứng được lưu tại:

```text
deployment/scripts/deploy-dashboard.sh
```

Bản chính thức đang được sử dụng nằm trong Application Repository.

Các phần sau giải thích từng trách nhiệm của Script.

---

## 17. Deployment Input Validation

### 17.1. Required Argument

```bash
local tag="${1:?Usage: deploy-dashboard.sh <image-tag>}"
```

Deployment Script yêu cầu Image Tag làm Input.

Ví dụ:

```bash
./scripts/deploy-dashboard.sh homelab-13-397b4bb
```

Nếu Argument bị thiếu hoặc rỗng, Bash báo lỗi.

### 17.2. Validate Image Tag

```bash
validate_image_tag() {
    local tag="$1"

    if [[ ! "$tag" =~ ^homelab-[0-9]+-[0-9a-f]{7,}$ ]]; then
        echo "Invalid homelab image tag: $tag" >&2
        return 1
    fi
}
```

Tag Convention:

```text
homelab-<build-number>-<commit-hash>
```

Mục đích:

- Ngăn triển khai nhầm Production Image.
- Giảm nguy cơ Input không hợp lệ.
- Đảm bảo Image Tag phù hợp với Deployment Policy.

Validation không xác minh Image thực sự tồn tại hoặc Image đã vượt qua Quality Gate.

Những điều kiện đó cần được kiểm tra bằng các cơ chế khác.

### 17.3. Construct Image Reference

```bash
IMAGE_REPOSITORY="duongbd1997/lacdau-dashboard"

target_image="${IMAGE_REPOSITORY}:${tag}"
```

Script nhận Image Tag thay vì nhận một Image Repository tùy ý.

Điều này giới hạn phạm vi Image mà Script được thiết kế để triển khai.

---

## 18. Pull Container Image

### 18.1. Pull Function

```bash
pull_image() {
    local image="$1"

    echo "=== Pull Image ==="

    DASHBOARD_IMAGE="$image" \
        docker compose pull dashboard
}
```

### 18.2. Pull Before Deployment

Target Image cần được tải trước khi thay đổi Runtime Container.

```mermaid
flowchart TD
    A[Pull Target Image] --> B{Pull Successful?}
    B -->|Yes| C[Update Container]
    B -->|No| D[Stop Deployment]
    D --> E[Existing Container Unchanged]
```

Nếu Image không tồn tại hoặc Registry Authentication thất bại, Deployment dừng trước khi thay thế Container hiện tại.

Không cần Rollback nếu Runtime State chưa bị thay đổi.

### 18.3. Registry Authentication

Trong Lab, Deployment Host có thể pull Dashboard Image mà không cần Docker Hub Login vì Repository cho phép Public Pull.

Nếu sử dụng Private Registry, Deployment Host cần quyền đọc Image.

Nên phân tách:

| Environment | Registry Permission |
|---|---|
| CI Build Agent | Read và Write |
| Runtime Host | Read-only |

Runtime Host không cần quyền Push Image nếu nó chỉ thực hiện Deployment.

---

## 19. Selective Deployment

### 19.1. Update a Single Service

```bash
DASHBOARD_IMAGE="$image" \
    docker compose up -d \
        --no-deps \
        --pull never \
        --wait \
        --wait-timeout 60 \
        dashboard
```

### 19.2. Command Options

| Option | Responsibility |
|---|---|
| `-d` | Run Containers in Detached Mode |
| `--no-deps` | Không khởi động các Dependent Services |
| `--pull never` | Không tự động pull Image trong bước này |
| `--wait` | Chờ Services ở trạng thái running hoặc healthy |
| `--wait-timeout 60` | Giới hạn thời gian chờ |
| `dashboard` | Chỉ định Service cần cập nhật |

Target Image đã được tải trong Pull Stage.

`--pull never` đảm bảo bước cập nhật sử dụng Image đã có trên Local Docker Engine.

### 19.3. Why Selective Deployment?

Không cần recreate toàn bộ Application Stack khi chỉ Dashboard thay đổi.

Selective Deployment giúp:

- Giảm Deployment Scope.
- Hạn chế gián đoạn các Service khác.
- Giữ nguyên Database Container.
- Giữ nguyên Persistent Data.
- Giảm thời gian triển khai.
- Giảm nguy cơ lỗi không liên quan.

### 19.4. Verification

```bash
docker compose ps -a
```

Trong Lab, Dashboard có thể được triển khai độc lập trong khi Auth, Backend và PostgreSQL vẫn ở trạng thái stopped.

Điều này chứng minh Deployment Command chỉ tác động đến Service được chỉ định.

Nó không chứng minh toàn bộ ứng dụng nghiệp vụ đang hoạt động.

---

## 20. Container Lifecycle and Application Readiness

### 20.1. Running Is Not Ready

Container có thể ở trạng thái running trong khi Application bên trong chưa sẵn sàng phục vụ Request.

Ví dụ:

- Application đang khởi tạo.
- Database Connection chưa sẵn sàng.
- Framework đang load Configuration.
- Web Server chưa bind Port.
- Application bị lỗi nhưng Process vẫn tồn tại.

```mermaid
flowchart LR
    A[Container Created]
    A --> B[Container Started]
    B --> C[Application Initializing]
    C --> D[Application Ready]
```

Container Started và Application Ready là hai trạng thái khác nhau.

### 20.2. Process State

Docker có thể báo:

```text
Up
```

Điều này chủ yếu cho biết Main Process của Container đang chạy.

Nó không đảm bảo HTTP Endpoint hoặc Business Functionality hoạt động.

### 20.3. Health State

Nếu Container có Healthcheck, Docker có thể báo:

```text
starting
healthy
unhealthy
```

Health State được xác định dựa trên kết quả Healthcheck Command.

Healthcheck chỉ có ý nghĩa trong phạm vi điều kiện mà nó kiểm tra.

---

## 21. Docker Healthcheck

### 21.1. Healthcheck Configuration

Dashboard Runtime Configuration:

```yaml
services:
  dashboard:
    image: ${DASHBOARD_IMAGE:?DASHBOARD_IMAGE is required}

    restart: "no"

    ports:
      - "5173:80"

    healthcheck:
      test:
        - CMD
        - wget
        - -q
        - -O
        - /dev/null
        - http://127.0.0.1/

      interval: 5s
      timeout: 3s
      retries: 5
      start_period: 10s
```

### 21.2. Healthcheck Parameters

| Parameter | Description |
|---|---|
| `test` | Command kiểm tra sức khỏe ứng dụng |
| `interval` | Khoảng thời gian giữa các lần kiểm tra |
| `timeout` | Thời gian tối đa cho một lần kiểm tra |
| `retries` | Số lần thất bại liên tiếp trước khi đánh dấu unhealthy |
| `start_period` | Khoảng thời gian khởi tạo được ưu tiên trước khi tính lỗi |

Trong `start_period`, các lần Healthcheck thất bại thường không được tính vào Failure Threshold. Nếu Healthcheck thành công trong khoảng thời gian này, Container có thể được xem là đã khởi động và các lỗi tiếp theo được tính bình thường.

Không nên giả định Container luôn phải chờ hết `start_period` mới có thể healthy.

### 21.3. Healthcheck Execution Context

Healthcheck Command chạy bên trong Container.

Do đó:

```text
http://127.0.0.1/
```

đại diện cho Nginx Server bên trong Dashboard Container.

Healthcheck không sử dụng Host Port `5173`.

### 21.4. Inspect Health State

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{.State.Health.Status}}'
```

Kiểm tra toàn bộ Healthcheck Result:

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{json .State.Health}}'
```

Nếu Container không được cấu hình Healthcheck, `.State.Health` có thể không tồn tại.

### 21.5. Healthcheck Tool Availability

Healthcheck Command chỉ hoạt động nếu Tool tương ứng tồn tại trong Container Image.

Kiểm tra:

```bash
docker compose exec dashboard \
    command -v wget
```

Thực thi thủ công:

```bash
docker compose exec dashboard \
    wget -q -O /dev/null http://127.0.0.1/
```

Trong Lab, Nginx Alpine Image đã được kiểm chứng có Tool cần thiết.

Không nên giả định mọi Base Image đều có `curl`, `wget` hoặc Shell.

### 21.6. Healthcheck Limitations

Docker Healthcheck không mặc định:

- Restart Container khi unhealthy.
- Rollback Image.
- Đảm bảo Business Logic hoạt động.
- Kiểm tra toàn bộ External Dependencies.
- Đảm bảo Browser có thể sử dụng ứng dụng.

Healthcheck cung cấp Health Signal cho các công cụ điều phối hoặc Automation Script.

---

## 22. Waiting for Application Readiness

### 22.1. Docker Compose --wait

```bash
docker compose up -d \
    --wait \
    --wait-timeout 60 \
    dashboard
```

Docker Compose chờ Service đạt trạng thái running hoặc healthy.

Nếu Service có Healthcheck, Compose sử dụng Health State để xác định readiness của Service đó.

Nếu Service không có Healthcheck, trạng thái running có thể đã đủ để `--wait` hoàn thành.

### 22.2. Without Healthcheck

```text
Container Started
        ↓
Compose reports success
        ↓
Application may still be initializing
```

### 22.3. With Healthcheck

```text
Container Started
        ↓
Application Initializing
        ↓
Healthcheck Execution
        ↓
Healthy
        ↓
Compose reports success
```

### 22.4. Important Verification

Không chỉ dựa vào chữ `Healthy` trong Compose Progress Output.

Cần kiểm tra Container thực sự có Healthcheck Configuration:

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{json .Config.Healthcheck}}'
```

Và Health State:

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{json .State.Health}}'
```

Trong quá trình thực hành, chúng ta từng chạy Compose với `--wait` nhưng Container chưa có Healthcheck vì cấu hình được chỉnh sửa nhầm File.

Sau khi cập nhật đúng Compose File, Container mới có Health State thực sự.

### 22.5. Why Not Just Sleep?

Ví dụ:

```bash
sleep 30

curl http://localhost:5173/
```

Fixed Sleep có các hạn chế:

- Có thể chờ lâu hơn cần thiết.
- Có thể không đủ nếu Application khởi động chậm.
- Không phản ánh trạng thái thực tế.
- Khó thích ứng với môi trường có tài nguyên khác nhau.

Healthcheck kết hợp với Timeout phù hợp hơn cho việc kiểm tra Application Readiness.

---

## 23. Smoke Testing

### 23.1. What Is a Smoke Test?

Smoke Test là một tập kiểm tra cơ bản nhằm xác nhận hệ thống sau Deployment có thể thực hiện những chức năng thiết yếu.

Smoke Test không thay thế Unit Test, Integration Test hoặc End-to-End Test.

### 23.2. Current Smoke Test

```bash
smoke_test() {
    echo "=== Smoke Test ==="

    curl \
        --fail \
        --silent \
        --show-error \
        --retry 10 \
        --retry-all-errors \
        --retry-delay 2 \
        --max-time 5 \
        http://localhost:5173/ \
        > /dev/null
}
```

### 23.3. Curl Options

| Option | Responsibility |
|---|---|
| `--fail` | Báo lỗi đối với HTTP Error Status phù hợp |
| `--silent` | Không hiển thị Progress Output |
| `--show-error` | Vẫn hiển thị Error Message |
| `--retry 10` | Cho phép tối đa 10 lần retry sau lần thử đầu |
| `--retry-all-errors` | Retry với phạm vi lỗi rộng hơn |
| `--retry-delay 2` | Chờ 2 giây giữa các lần retry |
| `--max-time 5` | Giới hạn thời gian cho mỗi lần transfer |

`--max-time` không phải giới hạn tổng thời gian của toàn bộ Retry Workflow.

Có thể sử dụng thêm `--retry-max-time` để giới hạn thời gian dành cho Retry nếu cần.

### 23.4. Smoke Test Execution Context

Smoke Test chạy trên Homelab Host thông qua Deployment Script.

Endpoint:

```text
http://localhost:5173/
```

Request đi qua Host Port Mapping đến Dashboard Container.

```mermaid
flowchart LR
    A[Homelab Smoke Test]
    A -->|localhost:5173| B[Docker Port Mapping]
    B -->|Container Port 80| C[Nginx]
```

Khác với Container Healthcheck, Smoke Test kiểm tra thêm đường truy cập qua Host Port.

### 23.5. Healthcheck vs Smoke Test

| Healthcheck | Smoke Test |
|---|---|
| Chạy bên trong Container | Chạy từ bên ngoài Container |
| Kiểm tra Internal Application Endpoint | Kiểm tra Deployment Access Path |
| Thực hiện định kỳ | Thực hiện sau Deployment |
| Cập nhật Docker Health State | Trả về kết quả cho Deployment Workflow |
| Có thể tiếp tục trong suốt vòng đời Container | Thường kết thúc sau khi kiểm chứng Deployment |

Hai cơ chế bổ sung cho nhau.

### 23.6. Current Smoke Test Limitations

Smoke Test hiện tại chỉ kiểm tra HTTP Endpoint của Nginx.

Nó chưa xác nhận:

- Dashboard JavaScript Bundle thực thi chính xác.
- Browser có thể đăng nhập.
- Auth Server hoạt động.
- Backend API hoạt động.
- Database Connection hoạt động.
- Business Workflow hoàn chỉnh.

HTTP 200 không đồng nghĩa với toàn bộ ứng dụng hoạt động đúng.

Trong Lab, Auth, Backend và Database có thể đang stopped nhưng Dashboard Smoke Test vẫn thành công.

---

## 24. Deployment Failure Encountered

### 24.1. Build #12

Trong lần Deployment tự động đầu tiên của Image Build #12, Jenkins thực hiện:

```text
Pull Image
    ↓
Recreate Container
    ↓
Start Container
    ↓
Smoke Test
```

Smoke Test thất bại với lỗi:

```text
curl: (56) Recv failure: Connection reset by peer
```

Jenkins đánh dấu Deployment thất bại.

Tuy nhiên, khi kiểm tra lại sau đó, Dashboard đã hoạt động và trả về HTTP 200.

### 24.2. State Inconsistency

Trạng thái sau lỗi:

```text
Running Container: Build #12

Persisted .env: Build #11
```

Container mới đã được triển khai nhưng Deployment Version chưa được lưu vì Script dừng tại Smoke Test.

### 24.3. Root Cause Analysis

Nguyên nhân được nghi ngờ là Application Readiness Race Condition.

Container đã được Docker báo Started nhưng đường truy cập HTTP chưa sẵn sàng ổn định khi Smoke Test thực thi.

Nguyên nhân chính xác ở mức Network hoặc Process chưa được chứng minh bằng Trace hoặc Packet Capture.

### 24.4. Resolution

Các thay đổi được bổ sung:

1. Docker Healthcheck.
2. Docker Compose `--wait`.
3. Docker Compose `--wait-timeout`.
4. Curl `--retry-all-errors`.
5. Persist Deployment Version sau khi kiểm tra thành công.

### 24.5. Lessons Learned

- Container Started không đảm bảo Application Ready.
- Network Error có thể xảy ra trong thời gian Application Startup.
- Retry Policy cần phù hợp với các Failure Mode thực tế.
- Deployment State chỉ nên được cập nhật sau khi kiểm chứng.
- Một Pipeline báo FAILURE không đồng nghĩa Runtime Container chưa bị thay đổi.

---

## 25. Persist Deployment Version

### 25.1. Persist Function

```bash
persist_version() {
    local image="$1"

    echo "=== Persist Deployment Version ==="

    sed -i \
        "s|^DASHBOARD_IMAGE=.*|DASHBOARD_IMAGE=${image}|" \
        .env
}
```

Function cập nhật Image Reference trong `.env`.

### 25.2. Persist After Verification

```mermaid
flowchart TD
    A[Pull Target Image]
    A --> B[Update Container]
    B --> C[Wait for Healthcheck]
    C --> D[Smoke Test]
    D --> E{Verification Passed?}
    E -->|Yes| F[Persist Version]
    E -->|No| G[Failure Handling]
```

Không cập nhật `.env` ngay khi bắt đầu Deployment.

Chỉ lưu phiên bản mới sau khi:

- Container Update thành công.
- Healthcheck thành công.
- Smoke Test thành công.

### 25.3. Limitations

Implementation hiện tại sử dụng `sed` để cập nhật `.env`.

Các hạn chế:

- Giả định `.env` tồn tại.
- Giả định `DASHBOARD_IMAGE` đã tồn tại.
- `sed` có thể trả về Exit Code 0 dù không có dòng nào được thay thế.
- Chưa kiểm tra lại Persisted Version sau khi cập nhật.
- Chưa thiết kế cơ chế Atomic State Update hoàn chỉnh.
- Chưa xử lý đồng thời nhiều Deployment Process.

Các hạn chế này được ghi nhận nhưng không mở rộng thêm trong Lab.

---

## 26. Idempotency

### 26.1. Definition

Idempotency là đặc tính mà việc thực hiện lại cùng một thao tác với cùng Input không tạo thêm những thay đổi trạng thái không cần thiết.

Đối với Deployment:

```text
Deploy Version A
        ↓
Version A Running
        ↓
Deploy Version A Again
        ↓
Version A Still Running
```

### 26.2. Docker Compose Behavior

Docker Compose có thể giữ nguyên Container hiện tại nếu Image và Service Configuration không thay đổi.

Ví dụ:

```bash
./scripts/deploy-dashboard.sh homelab-13-397b4bb
```

Khi thực thi lại cùng Image Reference, Compose không recreate Container trong lần kiểm thử đã thực hiện.

### 26.3. Verification

Kết quả đã quan sát:

```text
Previous image: homelab-13-397b4bb
Target image: homelab-13-397b4bb

Container lacdau-runtime-dashboard-1 Healthy

Deployment Successful

Exit code: 0
```

Container Creation Time và Uptime cho thấy Container được giữ nguyên.

### 26.4. Limitations

Deployment Script vẫn thực hiện:

- Pull Image.
- Health Verification.
- Smoke Test.
- Persist Version.

Idempotency không có nghĩa là không thực hiện bất kỳ Command nào.

Ngoài ra, Tag có thể bị ghi đè trên Registry. Cùng một Tag không đảm bảo luôn trỏ đến cùng Image Content.

Kết quả trên chứng minh hành vi triển khai lặp lại trong điều kiện Image và Configuration không thay đổi, không phải bảo đảm Idempotency tuyệt đối.

---

## 27. Jenkins Deployment Stage

### 27.1. Complete Stage

```groovy
stage('Deploy to Homelab') {
    when {
        expression {
            params.BUILD_MODE == 'homelab'
        }
    }

    options {
        timeout(
            time: 5,
            unit: 'MINUTES'
        )
    }

    steps {
        withCredentials([
            sshUserPrivateKey(
                credentialsId: 'homelab-deploy-ssh',
                keyFileVariable: 'SSH_KEY',
                usernameVariable: 'SSH_USER'
            )
        ]) {
            sh '''
                echo "Deploying image: $IMAGE_NAME"

                ssh -i "$SSH_KEY" \
                    -o IdentitiesOnly=yes \
                    -o BatchMode=yes \
                    -o StrictHostKeyChecking=yes \
                    -o ConnectTimeout=10 \
                    "$SSH_USER@host.docker.internal" \
                    "cd /home/duong/workspace/project-2024/shop && ./scripts/deploy-dashboard.sh '$IMAGE_TAG'"
            '''
        }
    }
}
```

Đây là trích đoạn Deployment Stage dựa trên implementation của Lab.

Jenkinsfile tham khảo đầy đủ được lưu tại:

```text
pipelines/dashboard.Jenkinsfile
```

### 27.2. Stage Responsibilities

Deployment Stage chỉ thực hiện:

- Kiểm tra Deployment Condition.
- Cấp phát SSH Credential.
- Kết nối đến Deployment Host.
- Truyền Image Tag.
- Tiếp nhận Exit Code.

Các Runtime Deployment Details nằm trong Deployment Script.

### 27.3. SSH Options

| Option | Responsibility |
|---|---|
| `-i` | Chỉ định Private Key File |
| `IdentitiesOnly=yes` | Giới hạn các Identity được sử dụng |
| `BatchMode=yes` | Không yêu cầu Interactive Authentication |
| `StrictHostKeyChecking=yes` | Yêu cầu Server Host Key hợp lệ |
| `ConnectTimeout=10` | Giới hạn thời gian thiết lập kết nối |

`ConnectTimeout` không giới hạn tổng thời gian Remote Command thực thi.

### 27.4. Remote Input

Jenkins truyền:

```text
IMAGE_TAG
```

Ví dụ:

```text
homelab-13-397b4bb
```

Deployment Script xây dựng Full Image Reference từ Repository cố định và Tag được truyền vào.

---

## 28. Conditional Execution with when

### 28.1. Purpose

`when` cho phép Jenkins quyết định một Stage có được thực thi hay không.

```groovy
when {
    expression {
        params.BUILD_MODE == 'homelab'
    }
}
```

### 28.2. Build Mode Policy

| Build Mode | CI | Homelab Deployment |
|---|---|---|
| homelab | Execute | Execute |
| production | Execute | Skip |

Production Build có thể tạo và push Image nhưng không tự động triển khai vào Homelab.

### 28.3. Why Separate Build and Deployment Conditions?

Build Target và Deployment Target có thể có các chính sách khác nhau.

Ví dụ:

- Feature Branch chỉ chạy Test.
- Development Branch triển khai Development Environment.
- Release Branch triển khai Staging.
- Production Deployment yêu cầu Manual Approval.

### 28.4. Stage Skipped

Một Stage bị bỏ qua bởi `when` không mặc định là lỗi.

Pipeline có thể kết thúc SUCCESS mặc dù Deployment Stage không được thực thi.

Do đó, cần phân biệt:

- Build Success.
- Image Published.
- Deployment Skipped.
- Deployment Success.

---

## 29. Deployment Timeout

### 29.1. Why Timeout?

Deployment có thể bị treo do:

- Network Failure.
- Registry Unavailable.
- SSH Connection Problem.
- Container Startup Problem.
- Healthcheck không hoàn thành.
- Remote Process không kết thúc.

Timeout giúp tránh việc Jenkins giữ Executor vô thời hạn.

### 29.2. Multiple Timeout Levels

| Layer | Configuration |
|---|---|
| SSH Connection | `ConnectTimeout=10` |
| Docker Compose Readiness | `--wait-timeout 60` |
| Curl Request | `--max-time 5` |
| Jenkins Deployment Stage | `timeout(time: 5, unit: 'MINUTES')` |

Các Timeout này có phạm vi khác nhau.

### 29.3. Timeout Budget

Tổng Deployment Duration có thể bao gồm:

```text
SSH Connection
    +
Image Pull
    +
Container Update
    +
Healthcheck Wait
    +
Smoke Test Retries
    +
Rollback nếu cần
```

Jenkins Stage Timeout cần đủ lớn để bao gồm các thao tác phục hồi.

Nếu Jenkins Timeout xảy ra giữa Deployment hoặc Rollback, Runtime State có thể chưa được khôi phục hoàn chỉnh.

Việc hủy SSH Client cũng không đảm bảo Remote Process luôn được kết thúc theo cách an toàn.

### 29.4. Current Limitation

Lab chưa tính toán Worst-case Timeout Budget đầy đủ.

Chưa triển khai cơ chế Recovery riêng cho trường hợp:

- Jenkins bị hủy.
- SSH Connection bị ngắt.
- Deployment Script bị kill.
- Homelab mất điện.
- Docker Engine bị dừng giữa Deployment.

---

## 30. Deployment Concurrency

### 30.1. Concurrent Deployment Problem

Giả sử hai Build cùng triển khai Dashboard:

```text
Build #14 → Deploy Version B

Build #15 → Deploy Version C
```

Nếu hai Deployment Process chạy đồng thời, có thể xảy ra:

- Version B ghi đè Version C.
- `.env` không khớp với Running Container.
- Smoke Test kiểm tra nhầm phiên bản.
- Rollback khôi phục sai Previous Version.

### 30.2. Jenkins Job-level Protection

Có thể sử dụng:

```groovy
options {
    disableConcurrentBuilds()
}
```

Điều này ngăn nhiều Build của cùng một Jenkins Job thực thi đồng thời.

Build tiếp theo chờ Build hiện tại kết thúc.

### 30.3. Limitations

Job-level Protection không ngăn:

- Manual Deployment.
- Một Jenkins Job khác.
- Một Automation Tool khác.
- Một SSH Session khác.

### 30.4. Deployment-level Lock

Một phương pháp bổ sung trên Linux là sử dụng `flock` để bảo vệ Critical Section của Deployment Script.

Ví dụ concept:

```bash
exec 9>/tmp/lacdau-dashboard-deploy.lock

flock -n 9 || {
    echo "Another deployment is running" >&2
    exit 1
}
```

Lock cần bao phủ toàn bộ quá trình đọc Previous State, Deployment, Verification, Persist và Rollback.

Đây chỉ là hướng mở rộng.

Deployment Lock chưa được triển khai trong Lab hiện tại.

---

## 31. Successful End-to-End Deployment

### 31.1. Build #13

Sau khi bổ sung Healthcheck và Readiness Verification, Jenkins đã triển khai thành công:

```text
duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

Workflow được kiểm chứng:

```text
Checkout Source Code
        ↓
Install Dependencies
        ↓
Generate Types
        ↓
Type Check
        ↓
Unit Test
        ↓
Build Application
        ↓
Archive Artifacts
        ↓
Build Docker Image
        ↓
Push Docker Image
        ↓
SSH Remote Deployment
        ↓
Pull Image
        ↓
Update Container
        ↓
Healthcheck
        ↓
Smoke Test
        ↓
Persist Deployment Version
```

### 31.2. Runtime Verification

```bash
docker compose ps dashboard
```

Kết quả:

```text
Image:
duongbd1997/lacdau-dashboard:homelab-13-397b4bb

Status:
Up (healthy)
```

Kiểm tra Persisted Version:

```bash
grep '^DASHBOARD_IMAGE=' .env
```

Kết quả:

```text
DASHBOARD_IMAGE=duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

Kiểm tra HTTP:

```bash
curl -I http://localhost:5173/
```

Kết quả:

```text
HTTP/1.1 200 OK
Server: nginx/1.31.9
```

### 31.3. Deployment Success Criteria

Deployment được xem là thành công trong phạm vi Lab khi:

- Target Image được tải thành công.
- Container sử dụng Target Image.
- Container đạt Health State healthy.
- Smoke Test thành công.
- Deployment Version được lưu.
- Deployment Script trả về Exit Code 0.

---

## 32. Troubleshooting

### 32.1. SSH Connection Failure

Kiểm tra Host Gateway:

```bash
docker compose exec frontend-agent \
    getent hosts host.docker.internal
```

Kiểm tra SSH Server trên Homelab:

```bash
systemctl status ssh
```

Kiểm tra Server Host Key:

```bash
docker compose exec frontend-agent \
    ssh-keygen \
        -F host.docker.internal \
        -f /etc/ssh/ssh_known_hosts
```

### 32.2. Permission Denied

Kiểm tra:

- Jenkins Credential ID.
- SSH Username.
- Deployment Public Key trong `authorized_keys`.
- SSH File Permissions.
- SSH Server Configuration.
- Deployment User Permission.

Không thay đổi Private Key hoặc tắt Host Key Verification trước khi xác định đúng loại lỗi.

### 32.3. Registry Pull Failure

```bash
docker pull \
    duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

Kiểm tra:

- Repository Name.
- Image Tag.
- Registry Availability.
- Network Connectivity.
- Registry Authentication.
- Image Access Permission.

### 32.4. Compose Configuration Failure

Trong Deployment Directory:

```bash
docker compose config --quiet
```

Kiểm tra các Service:

```bash
docker compose config --services
```

Không in toàn bộ Resolved Compose Configuration vào Public Logs nếu cấu hình chứa Secrets.

### 32.5. Container Startup Failure

```bash
docker compose ps -a

docker compose logs --tail 100 dashboard
```

Kiểm tra Container State:

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{json .State}}'
```

### 32.6. Healthcheck Failure

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{json .State.Health}}'
```

Thực thi Healthcheck thủ công:

```bash
docker compose exec dashboard \
    wget -O /dev/null http://127.0.0.1/
```

Kiểm tra:

- Healthcheck Tool có tồn tại.
- Application đang listen đúng Port.
- Healthcheck Endpoint chính xác.
- Startup Time.
- Timeout.
- Container Logs.

### 32.7. Smoke Test Failure

```bash
curl -v http://localhost:5173/
```

Kiểm tra:

- Host Port Mapping.
- Application Health.
- Firewall.
- HTTP Response.
- Network Connectivity.
- Application Readiness.

### 32.8. Deployment State Drift

Kiểm tra Persisted State:

```bash
grep '^DASHBOARD_IMAGE=' .env
```

Kiểm tra Actual State:

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{.Config.Image}}'
```

Nếu hai giá trị khác nhau, cần xác định phiên bản nào đã được kiểm chứng trước khi thực hiện Deployment hoặc Rollback tiếp theo.

Không mặc định Running Version luôn là Last Known Good Version.

---

## 33. Docker Compose vs Kubernetes Deployment

Các kiến thức trong Lab có thể được chuyển sang Kubernetes.

| Docker Compose Lab | Kubernetes / Helm |
|---|---|
| Container Image | Container Image |
| Compose Service | Workload và Service |
| Runtime Compose File | Kubernetes Manifest |
| Parameterized Image | Deployment Container Image hoặc Helm Values |
| Runtime Environment Variables | ConfigMap, Secret và Pod Environment |
| Docker Network | Kubernetes Networking |
| Host Port Mapping | Service, Ingress hoặc Gateway |
| Docker Healthcheck | Startup, Readiness và Liveness Probes |
| Compose `--wait` | Rollout Status hoặc Helm Wait |
| Deployment Script | Deployment Automation |
| `.env` Deployment Version | Manifest hoặc Helm Release Configuration |
| Bash Rollback | Deployment Rollback hoặc Helm Rollback |
| SSH Deployment | Kubernetes API Authentication |
| Single-container Replacement | Rolling Update |

Các thành phần trong bảng có trách nhiệm tương tự ở một số khía cạnh nhưng không phải ánh xạ hoàn toàn tương đương.

### 33.1. Healthcheck vs Kubernetes Probes

Kubernetes phân tách các mục đích kiểm tra sức khỏe ứng dụng.

| Probe | Responsibility |
|---|---|
| Startup Probe | Xác nhận Application đã khởi động |
| Readiness Probe | Xác định Pod có sẵn sàng nhận Traffic |
| Liveness Probe | Xác định Container có cần được restart |

Docker Healthcheck không tự động cung cấp đầy đủ các hành vi này.

### 33.2. Deployment Readiness

Kubernetes có thể kiểm tra Rollout Progress:

```bash
kubectl rollout status deployment/dashboard \
    --timeout=120s
```

Helm có thể chờ Resources đạt điều kiện sẵn sàng:

```bash
helm upgrade --install dashboard ./chart \
    --wait \
    --timeout 5m
```

### 33.3. Rolling Update

Docker Compose Deployment trong Lab thay thế Container cũ bằng Container mới.

Điều này có thể gây Downtime.

Kubernetes Deployment có thể tạo Pod mới trước khi loại bỏ Pod cũ, tùy thuộc vào:

- Replica Count.
- Readiness Probe.
- `maxSurge`.
- `maxUnavailable`.
- Cluster Resources.
- Deployment Strategy.

Kubernetes không tự động đảm bảo Zero Downtime chỉ vì sử dụng Deployment.

### 33.4. Automatic Rollback

Kubernetes Deployment Controller không mặc định tự động rollback khi Rollout thất bại.

Cần một cơ chế bổ sung để thực hiện Rollback.

Ví dụ:

- CI/CD Failure Handling.
- Helm Rollback.
- Helm Upgrade với `--atomic` trên phiên bản hỗ trợ.
- Progressive Delivery Controller.

### 33.5. CI Reusability

Khi chuyển từ Docker Compose sang Kubernetes, phần CI có thể giữ nguyên:

```text
Checkout
    ↓
Test
    ↓
Build
    ↓
Docker Image
    ↓
Registry
```

Phần cần thay đổi chủ yếu là CD:

```text
Current CD:
SSH → Docker Compose → Runtime Host

Kubernetes CD:
Kubernetes API → Deployment / Helm → Cluster
```

Đây là lý do CI Pipeline nên tạo ra Artifact độc lập với Deployment Mechanism.

---

## 34. Verification Checklist

Các chức năng đã được thực hành và kiểm chứng:

- [x] Phân tách Build Workspace và Deployment Directory.
- [x] Frontend Agent truy cập Homelab Host Gateway.
- [x] Dedicated SSH Deployment Key.
- [x] SSH Public Key Authentication.
- [x] SSH Host Key Verification.
- [x] Jenkins SSH Credential Binding.
- [x] Remote Command Execution.
- [x] Independent Deployment Verification Job.
- [x] Parameterized Container Image.
- [x] Pull Image từ Container Registry.
- [x] Selective Service Deployment.
- [x] Docker Healthcheck.
- [x] Application Readiness Verification.
- [x] Docker Compose Wait.
- [x] HTTP Smoke Test.
- [x] Retry Policy cho Smoke Test.
- [x] Persist Deployment Version.
- [x] Conditional Homelab Deployment.
- [x] Deployment Stage Timeout Configuration.
- [x] Successful Automated Dashboard Deployment.
- [x] Repeated Deployment với cùng Image và Configuration.

---

## 35. Scope and Limitations

Lab tập trung vào việc hiểu và xây dựng Automated Deployment Workflow bằng Jenkins, SSH và Docker Compose.

Các nội dung chưa được triển khai hoặc chưa kiểm chứng đầy đủ:

- Fully Automated SCM Trigger.
- Production Deployment.
- Manual Approval Workflow.
- Dedicated Restricted Deployment User.
- Private Registry Pull Credentials.
- Deployment-level Lock.
- Automated Deployment Configuration Synchronization.
- Atomic Deployment State Persistence.
- Recovery khi Deployment Process bị kill.
- Zero Downtime Deployment.
- Blue-Green Deployment.
- Canary Deployment.
- Multi-host Deployment.
- Database Migration Automation.
- Full Application End-to-End Smoke Test.
- Kubernetes Deployment Automation.
- GitOps.

Automatic Rollback và Failure Injection được trình bày chi tiết trong tài liệu tiếp theo.

Repository Lab chỉ lưu Reference Implementation của Deployment Configuration và Script.

Không lưu toàn bộ Application Source Code, Application Environment Files hoặc Database Seed.

Do đó, bản lưu trữ phục vụ mục đích học tập và tham khảo, không phải một Application Deployment Package có thể khởi động độc lập hoàn toàn.

---

## 36. Summary

Continuous Delivery và Continuous Deployment không chỉ là việc chạy:

```bash
docker compose up -d
```

Một Deployment Workflow cần quản lý:

```text
Deployment Input
        ↓
Authentication
        ↓
Target Environment
        ↓
Image Availability
        ↓
Runtime Update
        ↓
Application Readiness
        ↓
Smoke Test
        ↓
Deployment State
        ↓
Failure Handling
```

Các nguyên tắc quan trọng:

1. Build Environment và Runtime Environment có trách nhiệm khác nhau.
2. Deployment nên sử dụng Artifact đã vượt qua các Quality Gate hiện có.
3. Credentials cần được quản lý bên ngoài Source Code.
4. SSH Authentication và Host Key Verification là hai cơ chế độc lập.
5. Container Running không đồng nghĩa Application Ready.
6. Healthcheck và Smoke Test có phạm vi kiểm tra khác nhau.
7. Deployment Version chỉ nên được lưu sau khi xác nhận thành công.
8. Deployment Script nên có thể kiểm thử độc lập với CI/CD System.
9. Deployment Timeout cần tính đến thời gian phục hồi.
10. Deployment Failure có thể làm thay đổi Runtime State dù Pipeline báo FAILURE.

Kết quả của phần này là một Automated Deployment Workflow có thể nhận Versioned Container Image từ Jenkins, triển khai vào Homelab và xác nhận trạng thái ứng dụng.

Phần tiếp theo sẽ giải quyết câu hỏi:

Điều gì xảy ra nếu phiên bản mới đã thay thế phiên bản cũ nhưng không thể hoạt động?

`04-rollback.md`
