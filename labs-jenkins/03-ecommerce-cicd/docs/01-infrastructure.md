# Phase 01 — Jenkins Infrastructure

> Lab: 03-ecommerce-cicd | Homelab | Kiểm chứng thành công ngày 19/12/2026

## 1. Mục tiêu

Xây dựng Jenkins Controller và hai Static Inbound Agent chuyên biệt để phục vụ CI/CD cho Lacdau. Tách môi trường build khỏi Controller, tách workspace giữa các Agent và sử dụng Docker daemon của Host để build/deploy.

## 2. Kiến trúc

```mermaid
graph TD
  C[Controller: 0 executors] -->|WebSocket / scheduling| F[Frontend Agent: 1 executor]
  C -->|WebSocket / scheduling| B[Backend Agent: 1 executor]
  F --- FV[Frontend workspace volume]
  B --- BV[Backend workspace volume]
  F -->|Docker socket| D[Host Docker daemon]
  B -->|Docker socket| D
  C --- CV[Jenkins home volume]
```

Controller và Agent cùng Compose network. Agent chủ động kết nối Controller qua `http://jenkins:8080`. Không cần publish port 50000 khi dùng WebSocket. Controller lưu cấu hình, điều phối Pipeline; Agent thực thi shell và build. Docker daemon chạy trên Host, không chạy trong Agent.

| Thành phần | Vai trò |
|---|---|
| Controller | Quản lý Job, queue, cấu hình, điều phối Pipeline |
| Node | Môi trường thực thi được đăng ký trong Jenkins |
| Agent | Chương trình kết nối môi trường thực thi với Controller |
| Executor | Slot thực thi công việc trên Node |
| Label | Điều kiện lựa chọn Node |
| Workspace | Thư mục làm việc được Jenkins cấp phát cho Job |
| Remoting | Cơ chế giao tiếp Controller–Agent |

Static Agent được tạo và duy trì thủ công, khác với dynamic Agent được cấp phát theo nhu cầu. Đăng ký Node không tự tạo container.

## 3. Chuẩn bị Host

Yêu cầu: Docker Engine, Docker Compose, quyền chạy Docker, port 8080 khả dụng. Lab đã chạy trên Ubuntu 24.04, x86_64.

```bash
docker version
docker compose version
docker ps
ss -lnt | grep ':8080'
ls -ln /var/run/docker.sock
stat -c '%g' /var/run/docker.sock
mkdir -p agents/{frontend,backend} docs pipelines
```

Nếu grep không trả kết quả thì không thấy listener TCP trên port 8080 tại thời điểm kiểm tra. GID socket của Homelab là 112; máy khác phải kiểm tra lại.

## 4. Khởi tạo Controller trước

Tạo `compose.yaml` ban đầu:

```yaml
name: 03-ecommerce-cicd
services:
  jenkins:
    image: jenkins/jenkins:lts-jdk21
    restart: "no"
    ports:
      - "8080:8080"
    volumes:
      - jenkins_home:/var/jenkins_home
volumes:
  jenkins_home:
```

```bash
docker compose up -d jenkins
docker compose ps
docker compose logs --tail=80 jenkins
docker compose exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

Mở `http://homelab.local:8080` (hoặc IP Host). Hoàn tất setup wizard, cài plugin Pipeline và các plugin cần thiết (có thể chọn suggested plugins), tạo tài khoản quản trị. Không chia sẻ initial password.

Manage Jenkins → Nodes → Built-In Node → Configure → Number of executors = 0 → Save.

Controller vẫn điều phối Pipeline khi không có executor. Không mount Docker socket vào Controller.

## 5. Đăng ký hai Node

Manage Jenkins → Nodes → New Node → Permanent Agent.

| Field | Frontend | Backend |
|---|---|---|
| Name | frontend-agent | backend-agent |
| Number of executors | 1 | 1 |
| Remote root directory | /home/jenkins/agent | /home/jenkins/agent |
| Labels | frontend | java |
| Usage | Only build jobs with matching label expressions | Tương tự |
| Launch method | Launch agent by connecting it to the controller | Tương tự |
| Availability | Keep this agent online as much as possible | Tương tự |

Hai Node Offline lúc này là bình thường. Mở trang từng Node và lấy secret trong hướng dẫn kết nối. Không lưu secret vào Git.

## 6. Xây dựng Custom Agent Images

### 6.1. Khảo sát base image

```bash
docker run --rm --entrypoint sh jenkins/inbound-agent:jdk21 -c '
  cat /etc/os-release
  id
  uname -m
  java -version
  git --version
  for tool in curl wget apt-get node npm mvn docker; do
    command -v "$tool" || echo "$tool: not installed"
  done
'
```

Kết quả đã quan sát: Debian 13 trixie, UID/GID 1000 (jenkins), Java 21, Git 2.47.3, có curl và apt-get, chưa có Node/NPM/Maven/Docker CLI.

### 6.2. Frontend — agents/frontend/Dockerfile

```dockerfile
FROM node:22-trixie-slim AS node-tools
FROM docker:29-cli AS docker-tools
FROM jenkins/inbound-agent:jdk21

USER root
COPY --from=node-tools /usr/local/bin/node /usr/local/bin/node
COPY --from=node-tools /usr/local/lib/node_modules/ /usr/local/lib/node_modules/
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
    && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
COPY --from=docker-tools /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker-tools /usr/local/libexec/docker/cli-plugins/ /usr/local/libexec/docker/cli-plugins/
USER jenkins
```

### 6.3. Backend — agents/backend/Dockerfile

```dockerfile
FROM maven:3.9-eclipse-temurin-21 AS maven-tools
FROM docker:29-cli AS docker-tools
FROM jenkins/inbound-agent:jdk21

USER root
COPY --from=maven-tools /usr/share/maven/ /usr/share/maven/
ENV MAVEN_HOME=/usr/share/maven
ENV PATH="${MAVEN_HOME}/bin:${PATH}"
COPY --from=docker-tools /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker-tools /usr/local/libexec/docker/cli-plugins/ /usr/local/libexec/docker/cli-plugins/
USER jenkins
```

### 6.4. Concept cần nhớ

- Mỗi FROM bắt đầu một stage mới. Các stage độc lập trừ khi chủ động FROM một stage trước.
- FROM kế thừa filesystem và image configuration (ENTRYPOINT, CMD, ENV, USER, WORKDIR...). COPY --from chỉ sao chép file được chọn, không kế thừa image configuration của stage nguồn.
- Mặc định stage cuối là image kết quả; --target cho phép chọn stage khác.
- ENTRYPOINT của Jenkins được kế thừa từ FROM cuối vì không khai báo ENTRYPOINT mới.
- --entrypoint sh chỉ override entrypoint của container được tạo, không sửa image.
- USER root dùng khi bổ sung công cụ; USER jenkins thiết lập user mặc định lúc chạy.
- PATH là danh sách thư mục shell tìm executable. ENV PATH bổ sung đường dẫn Maven và giữ PATH cũ. Symlink npm/npx giúp gọi chương trình từ /usr/local/bin.
- Sao chép binary giữa image cần tương thích kiến trúc và thư viện hệ thống. Không mặc định mọi binary đều portable.

### 6.5. Build và kiểm chứng

```bash
docker build -t jenkins-agent-frontend:local ./agents/frontend
docker build -t jenkins-agent-backend:local ./agents/backend

docker run --rm --entrypoint sh jenkins-agent-frontend:local -c '
  set -e; id; java -version; git --version; node --version; npm --version
  docker --version; docker compose version; docker buildx version
'
docker run --rm --entrypoint sh jenkins-agent-backend:local -c '
  set -e; id; java -version; git --version; mvn --version
  docker --version; docker compose version; docker buildx version
'

for image in jenkins/inbound-agent:jdk21 jenkins-agent-frontend:local jenkins-agent-backend:local; do
  docker image inspect "$image" --format '{{json .Config.Entrypoint}}'
done
```

ENTRYPOINT của ba image dự kiến giống nhau. Kiểm tra version CLI không yêu cầu kết nối daemon. Các công cụ đã chạy thành công: Node 22.24.0, NPM 10.9.9, Maven 3.9.16, Java 21.0.13.1, Docker CLI 29.10.2, Compose v5.8.1, Buildx v0.39.1. Tag image chưa pin digest nên lần build sau có thể khác version.

## 7. Kết nối Agent bằng Docker Compose

Tạo `.env.example`:

```dotenv
DOCKER_GID=112
FRONTEND_AGENT_SECRET=
BACKEND_AGENT_SECRET=
```

```bash
cp .env.example .env
chmod 600 .env
nano .env
```

Điền GID thực tế và secret tương ứng từng Node. Thêm `.env` vào `.gitignore`.

Thay compose.yaml ban đầu bằng cấu hình đầy đủ:

```yaml
name: 03-ecommerce-cicd
services:
  jenkins:
    image: jenkins/jenkins:lts-jdk21
    restart: "no"
    ports:
      - "8080:8080"
    volumes:
      - jenkins_home:/var/jenkins_home
  frontend-agent:
    image: jenkins-agent-frontend:local
    build:
      context: ./agents/frontend
    restart: "no"
    depends_on:
      - jenkins
    environment:
      JENKINS_URL: http://jenkins:8080
      JENKINS_AGENT_NAME: frontend-agent
      JENKINS_SECRET: ${FRONTEND_AGENT_SECRET:?Required}
      JENKINS_WEB_SOCKET: "true"
      JENKINS_AGENT_WORKDIR: /home/jenkins/agent
    group_add:
      - "${DOCKER_GID:?Required}"
    volumes:
      - frontend_workspace:/home/jenkins/agent
      - /var/run/docker.sock:/var/run/docker.sock
  backend-agent:
    image: jenkins-agent-backend:local
    build:
      context: ./agents/backend
    restart: "no"
    depends_on:
      - jenkins
    environment:
      JENKINS_URL: http://jenkins:8080
      JENKINS_AGENT_NAME: backend-agent
      JENKINS_SECRET: ${BACKEND_AGENT_SECRET:?Required}
      JENKINS_WEB_SOCKET: "true"
      JENKINS_AGENT_WORKDIR: /home/jenkins/agent
    group_add:
      - "${DOCKER_GID:?Required}"
    volumes:
      - backend_workspace:/home/jenkins/agent
      - /var/run/docker.sock:/var/run/docker.sock
volumes:
  jenkins_home:
  frontend_workspace:
  backend_workspace:
```

Compose mặc định tạo network chung, DNS nội bộ phân giải service name jenkins. localhost trong Agent là chính Agent, không phải Controller. `.env` cung cấp giá trị nội suy cho Compose; environment mới đưa các biến vào container. depends_on chỉ đảm bảo thứ tự khởi động, không đảm bảo Jenkins đã sẵn sàng. JENKINS_AGENT_WORKDIR là work directory của Remoting; remote root trong Node configuration quyết định nơi Jenkins cấp workspace.

```bash
docker compose config --quiet
docker compose up -d --no-build --pull never frontend-agent backend-agent
docker compose ps
docker compose logs --tail=50 frontend-agent backend-agent
```

Hai Node phải Online trên Jenkins UI. Dùng config --quiet để tránh in secret.

## 8. Docker outside of Docker (DooD)

Docker CLI trong Agent gửi API request qua socket được bind mount tới Docker daemon của Host. Không có daemon riêng trong Agent (khác DinD).

Socket có owner root, GID 112, mode srw-rw----. Bind mount làm socket xuất hiện trong container; group_add thêm supplementary GID 112 cho user jenkins để truy cập. Linux kiểm tra numeric ID, không bắt buộc group có tên docker trong container.

```bash
for agent in frontend-agent backend-agent; do
  docker compose exec "$agent" sh -c 'set -e; id; ls -ln /var/run/docker.sock; docker version; docker ps'
done
```

Đã xác nhận cả hai Agent nhìn thấy cùng ba container. Client 29.10.2 thương lượng API từ 1.57 xuống 1.52 với Server 29.1.3; đây không phải lỗi.

| Riêng từng Agent | Dùng chung trên Host daemon |
|---|---|
| Filesystem, workspace, toolchain | Images, containers, networks, volumes |
| Dependency cache mặc định | Build cache nếu dùng cùng builder |

Docker build truyền build context từ client tới builder. Ngược lại, docker run -v với host path được daemon diễn giải trên Host; không mặc định nhìn thấy workspace của Agent. Docker socket trao quyền gần tương đương root trên Host; không dùng mô hình này cho code không đáng tin cậy.

## 9. Kiểm tra workspace isolation

```bash
docker compose exec frontend-agent sh -c 'echo "Frontend workspace" > /home/jenkins/agent/isolation-test.txt'
docker compose exec frontend-agent cat /home/jenkins/agent/isolation-test.txt
docker compose exec backend-agent cat /home/jenkins/agent/isolation-test.txt
docker compose exec frontend-agent rm /home/jenkins/agent/isolation-test.txt
```

Frontend đọc được file, Backend báo No such file or directory (đã xác nhận). Hai named volume riêng dù cùng mount path. Đây là tách biệt filesystem mặc định, không phải security boundary tuyệt đối khi cùng truy cập Docker socket.

## 10. Kiểm tra Jenkins scheduling

New Item → infrastructure-verification → Pipeline → Pipeline script. Lưu script sau, Build Now, xem Console Output.

```groovy
pipeline {
    agent none
    stages {
        stage('Verify Frontend Agent') {
            agent { label 'frontend' }
            steps {
                sh '''
                    echo "Node: $NODE_NAME"
                    echo "Workspace: $WORKSPACE"
                    hostname
                    whoami
                    pwd
                    node --version
                    npm --version
                    docker version
                '''
            }
        }
        stage('Verify Backend Agent') {
            agent { label 'java' }
            steps {
                sh '''
                    echo "Node: $NODE_NAME"
                    echo "Workspace: $WORKSPACE"
                    hostname
                    whoami
                    pwd
                    java -version
                    mvn --version
                    docker version
                '''
            }
        }
    }
}
```

agent none: không cấp Agent chung cho toàn Pipeline. Stage-level agent chọn Node theo label và executor khả dụng. Hai Stage chạy tuần tự. Jenkins dùng node step bên dưới để cấp executor và workspace, giải phóng executor khi kết thúc block. sh chạy trên Agent được cấp phát, không chạy trên Controller.

Kết quả thực tế: Frontend chạy trên frontend-agent, Backend trên backend-agent; hostname khác nhau, user jenkins, cùng chuỗi đường dẫn /home/jenkins/agent/workspace/infrastructure-verification nhưng khác volume. Finished: SUCCESS.

## 11. Vận hành lại và troubleshooting

| Triệu chứng | Kiểm tra |
|---|---|
| Controller không truy cập được | docker compose ps, logs jenkins, port 8080 |
| Agent Offline | logs Agent, URL, Node name, secret, WebSocket, network, Controller readiness |
| Job chờ executor | Node Online, label đúng, executor khả dụng |
| Docker permission denied | id, ls -ln socket, GID thực tế, group_add |
| docker: not found | Custom Image, PATH, image đang chạy |
| Workspace permission denied | UID/GID, quyền sở hữu volume, remote root |
| Tool thiếu hoặc lỗi thư viện | Kiểm tra Dockerfile, binary, base OS và architecture |

```bash
# Tạm dừng, giữ container và volume
docker compose stop
# Chạy lại container hiện có
docker compose start
# Xóa container/network, giữ named volumes
docker compose down
# Tạo lại từ image hiện có
docker compose up -d --no-build --pull never
# Sau khi sửa Dockerfile
docker compose build frontend-agent
docker compose up -d --no-deps frontend-agent
```

Không dùng docker compose down -v nếu muốn giữ cấu hình Jenkins và workspace. Khi dựng trên Host mới, khởi tạo Controller, đăng ký Node và lấy secret mới trước khi chạy hai Agent. Nếu dùng compose đầy đủ ngay từ đầu, cần cung cấp biến nội suy bắt buộc hoặc tạm dùng compose Controller-only ở mục 4.

## 12. Checklist dựng lại từ đầu

- [ ] Kiểm tra Docker, Compose, port và GID socket.
- [ ] Tạo Controller-only Compose, khởi động và hoàn tất setup.
- [ ] Đặt Controller executors = 0.
- [ ] Đăng ký hai Permanent Node, label, executor và remote root.
- [ ] Build và kiểm tra hai Custom Agent Images.
- [ ] Tạo .env, lấy secret đúng Node, bảo vệ file.
- [ ] Cập nhật Compose đầy đủ, khởi động Agent.
- [ ] Xác nhận hai Node Online.
- [ ] Kiểm tra Docker Client/Server từ cả hai Agent.
- [ ] Kiểm tra workspace isolation.
- [ ] Chạy Pipeline verification và xác nhận SUCCESS.
- [ ] Commit cấu hình, Dockerfile và notes; không commit .env.

## 13. Phạm vi và giới hạn

Phase 1 đã kiểm chứng kết nối, toolchain, Docker API, workspace isolation và scheduling. Chưa kiểm chứng checkout private Git repository, build Docker image từ workspace, Maven build tương thích Java 17 của ứng dụng, test database, registry hay deployment. Đây là các bước của phase sau.

Thiết kế lab chọn static Agent, một executor mỗi Agent, shared Host daemon, restart no và tag image chưa pin digest. Chưa phải cấu hình production hardening: chưa có TLS, socket isolation hoặc cơ chế backup được kiểm chứng. File này là runbook tổng hợp từ lab đã thực hiện; các lệnh khôi phục trên Host mới và troubleshooting là hướng dẫn bổ sung, chưa được chạy lại toàn bộ từ đầu.