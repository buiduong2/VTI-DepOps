# 02 — Continuous Integration with Jenkins

## 1. Objectives

Mục tiêu của phần này là xây dựng một Continuous Integration Pipeline cho ứng dụng Frontend thực tế, đồng thời hiểu các concept cốt lõi của Jenkins thông qua quá trình triển khai.

Các kiến thức chính:

- Pipeline as Code.
- Declarative Pipeline.
- Job, Build, Stage và Step.
- Agent Allocation.
- Source Code Management.
- Workspace Management.
- Dependency Management.
- Quality Gates.
- Automated Testing.
- Test Reports.
- Build Parameters.
- Environment Variables.
- Artifact Management.
- Docker Image Build.
- Image Versioning.
- Container Registry.
- Credentials Management.

### Application Stack

Ứng dụng được sử dụng trong Lab là Lacdau Dashboard:

| Component | Technology |
|---|---|
| Frontend Framework | Vue.js |
| Programming Language | TypeScript |
| Build Tool | Vite |
| Package Manager | NPM |
| Testing Framework | Vitest |
| Web Server | Nginx |
| CI Server | Jenkins |
| Container Runtime | Docker |
| Container Registry | Docker Hub |

Application Source Code nằm trong private repository `project-2024`.

Repository Lab chỉ lưu Reference Implementation của Jenkinsfile và các cấu hình liên quan, không lưu toàn bộ Application Source Code.

---

## 2. Continuous Integration Overview

Continuous Integration (CI) là quá trình tích hợp các thay đổi Source Code thường xuyên, kết hợp với việc tự động kiểm tra, kiểm thử và build ứng dụng.

Mục tiêu của CI:

- Phát hiện lỗi sớm.
- Đảm bảo Source Code có thể build được.
- Kiểm tra tính tương thích giữa các thay đổi.
- Giảm phụ thuộc vào môi trường của Developer.
- Tạo ra Build Artifact có thể truy xuất nguồn gốc.
- Chuẩn bị phiên bản ứng dụng cho quá trình Deployment.

### CI Pipeline Flow

```mermaid
flowchart TD
    A[Source Code Repository] --> B[Checkout]
    B --> C[Install Dependencies]
    C --> D[Generate Types]
    D --> E[Type Check]
    E --> F[Unit Test]
    F --> G[Build Application]
    G --> H[Archive Artifacts]
    H --> I[Build Docker Image]
    I --> J[Push Docker Image]
    J --> K[Container Registry]
```

Trong phạm vi Lab này, CI kết thúc khi Docker Image được push thành công lên Container Registry.

Quá trình triển khai Image vào Runtime Environment thuộc phần CD.

---

## 3. Jenkins Pipeline Fundamentals

### 3.1. Job

Job là một đơn vị công việc được cấu hình trong Jenkins.

Một Job có thể chứa:

- Source Code Repository.
- Build Configuration.
- Pipeline Definition.
- Build Parameters.
- Build Triggers.
- Build History.

Trong Lab, Job chính có tên:

```text
lacdau-dashboard
```

Job đại diện cho toàn bộ quy trình CI/CD của Dashboard.

### 3.2. Build

Build là một lần thực thi cụ thể của Job.

Ví dụ:

```text
lacdau-dashboard
├── Build #10
├── Build #11
├── Build #12
└── Build #13
```

Mỗi Build có thể có:

- Build Number.
- Git Commit.
- Build Parameters.
- Console Output.
- Execution Duration.
- Build Result.
- Test Reports.
- Archived Artifacts.

Build Number được Jenkins cung cấp thông qua Environment Variable:

```bash
$BUILD_NUMBER
```

Build Number chỉ có ý nghĩa trong phạm vi Job tương ứng, không phải định danh toàn cục của Jenkins.

### 3.3. Pipeline

Pipeline mô tả toàn bộ Workflow mà Jenkins cần thực thi.

Pipeline có thể bao gồm cả CI và CD.

Jenkins hỗ trợ hai cú pháp Pipeline chính:

| Type | Description |
|---|---|
| Declarative Pipeline | Cấu trúc khai báo, có quy tắc rõ ràng |
| Scripted Pipeline | Linh hoạt hơn, sử dụng Groovy DSL trực tiếp |

Lab sử dụng Declarative Pipeline.

Ví dụ:

```groovy
pipeline {
    agent { label 'frontend' }

    stages {
        stage('Build') {
            steps {
                sh 'npm run build'
            }
        }
    }
}
```

### 3.4. Stage

Stage là một nhóm công việc có mục đích cụ thể trong Pipeline.

Ví dụ:

```groovy
stage('Install Dependencies') {
    steps {
        sh 'npm ci'
    }
}
```

Stage giúp:

- Phân chia Workflow theo trách nhiệm.
- Quan sát tiến độ Build.
- Xác định vị trí xảy ra lỗi.
- Theo dõi thời gian thực thi.
- Tổ chức Pipeline dễ bảo trì hơn.

Stage không mặc định tạo ra một Container, Process, Agent hoặc Workspace riêng.

### 3.5. Step

Step là một thao tác được thực thi bên trong Pipeline.

Ví dụ:

```groovy
steps {
    checkout scm
    sh 'npm ci'
    sh 'npm run test:ci'
}
```

Một số Jenkins Steps thường gặp:

| Step | Responsibility |
|---|---|
| `sh` | Thực thi Shell Command |
| `checkout` | Checkout Source Code |
| `dir` | Thay đổi Working Directory trong một block |
| `deleteDir` | Xóa nội dung Working Directory hiện tại |
| `echo` | In thông tin ra Console |
| `junit` | Thu thập JUnit Test Report |
| `archiveArtifacts` | Lưu Build Artifacts |
| `withCredentials` | Cung cấp Credential trong phạm vi block |
| `script` | Thực thi Scripted Pipeline logic |

Các Step có thể được cung cấp bởi Jenkins Core hoặc Jenkins Plugins.

### 3.6. Relationship

```mermaid
flowchart TD
    A[Job] --> B[Build 1]
    A --> C[Build 2]
    A --> D[Build 3]
    C --> E[Pipeline Execution]
    E --> F[Stage: Checkout]
    E --> G[Stage: Test]
    E --> H[Stage: Build]
    G --> I[Step: sh]
    G --> J[Step: junit]
```

---

## 4. Pipeline as Code

Pipeline as Code là phương pháp quản lý Pipeline Definition dưới dạng Source Code trong Version Control System.

Thay vì khai báo toàn bộ Pipeline trực tiếp trên Jenkins UI, Pipeline được lưu trong file `Jenkinsfile`.

### Application Repository Structure

```text
project-2024/
└── shop/
    ├── backend/
    ├── auth-server/
    └── dash-board/
        ├── Jenkinsfile
        ├── package.json
        ├── package-lock.json
        ├── Dockerfile
        ├── .dockerignore
        ├── nginx.conf
        └── src/
```

Jenkinsfile chính thức:

```text
shop/dash-board/Jenkinsfile
```

Bản tham khảo trong Lab:

```text
pipelines/dashboard.Jenkinsfile
```

### Benefits

- Pipeline có Version History.
- Có thể Code Review các thay đổi CI/CD.
- Pipeline thay đổi cùng với Application Source Code.
- Có thể tái sử dụng và khôi phục cấu hình.
- Giảm phụ thuộc vào thao tác thủ công trên Jenkins UI.

### Source of Truth

Application Repository là Source of Truth của Jenkinsfile đang hoạt động.

Jenkinsfile trong Lab chỉ là Reference Implementation tại thời điểm hoàn thành Lab.

Hai file không được đồng bộ tự động và không được xem là hai Pipeline Definition hoạt động song song.

---

## 5. Jenkins Job Configuration

Tạo một Pipeline Job với các cấu hình:

| Property | Value |
|---|---|
| Job Name | lacdau-dashboard |
| Job Type | Pipeline |
| Definition | Pipeline script from SCM |
| SCM | Git |
| Repository URL | git@github.com:buiduong2/project-2024.git |
| Credentials | lacdau-github-ssh |
| Branch Specifier | */master |
| Script Path | shop/dash-board/Jenkinsfile |
| Lightweight Checkout | Enabled |

### Lightweight Checkout

Lightweight Checkout cho phép Jenkins lấy Jenkinsfile từ SCM mà không cần checkout toàn bộ Application Repository chỉ để đọc Pipeline Definition, nếu SCM hỗ trợ.

Cần phân biệt hai hoạt động:

1. Jenkins lấy Jenkinsfile để biết Pipeline cần thực thi những gì.
2. Agent checkout Application Source Code vào Workspace để thực hiện Build.

Đây là hai hoạt động khác nhau.

---

## 6. Agent Allocation

Pipeline sử dụng Frontend Agent:

```groovy
pipeline {
    agent { label 'frontend' }

    stages {
        // Pipeline stages
    }
}
```

Jenkins tìm Agent:

- Đang Online.
- Có Label phù hợp.
- Có Executor khả dụng.

Frontend Agent đã được chuẩn bị sẵn:

- Java Runtime phục vụ Jenkins Remoting.
- Git.
- Node.js 22.
- NPM.
- Docker CLI.
- Docker Compose Plugin.
- Docker Buildx Plugin.

### Pipeline-level Agent

```groovy
pipeline {
    agent { label 'frontend' }

    stages {
        // All stages
    }
}
```

Agent được cấp phát cho toàn bộ Pipeline.

Các Stage sử dụng cùng Agent Allocation và thông thường cùng Workspace.

### Stage-level Agent

```groovy
pipeline {
    agent none

    stages {
        stage('Frontend') {
            agent { label 'frontend' }

            steps {
                sh 'node --version'
            }
        }

        stage('Backend') {
            agent { label 'java' }

            steps {
                sh 'mvn --version'
            }
        }
    }
}
```

Mỗi Stage có thể cấp phát Agent riêng.

Không nên giả định các Stage sử dụng chung Workspace khi chạy trên những Agent khác nhau.

Nếu cần chuyển File giữa các Agent, có thể sử dụng:

- `stash` và `unstash`.
- Artifact Storage.
- External Object Storage.
- Container Registry.

Lab Dashboard sử dụng Pipeline-level Agent vì toàn bộ CI Workflow sử dụng cùng một Toolchain.

---

## 7. Source Code Management

### 7.1. SSH Credentials

Application Repository là Private Repository.

Jenkins sử dụng SSH Deploy Key riêng để đọc Source Code.

Credential được tạo trong Jenkins:

```text
Kind: SSH Username with private key
ID: lacdau-github-ssh
Username: git
Scope: Global
```

Public Key được đăng ký trong GitHub Repository dưới dạng Deploy Key có quyền Read-only.

Private Key được lưu trong Jenkins Credentials Store.

Không lưu Private Key trong:

- Jenkinsfile.
- Git Repository.
- Docker Image.
- Agent Environment File.
- Application Workspace.

### 7.2. SSH Host Key Verification

SSH Authentication và SSH Host Key Verification là hai vấn đề khác nhau.

Authentication xác nhận Jenkins có quyền truy cập Repository.

Host Key Verification xác nhận Jenkins đang kết nối đến đúng SSH Server.

Trong Lab, Git Host Key Verification sử dụng chiến lược Accept First Connection.

Đây là Trust On First Use (TOFU). Với môi trường Production, nên xác minh Host Key trước khi tin cậy.

### 7.3. Checkout Stage

```groovy
options {
    skipDefaultCheckout()
}

stages {
    stage('Checkout') {
        steps {
            deleteDir()
            checkout scm
        }
    }
}
```

`skipDefaultCheckout()` vô hiệu hóa bước checkout Source Code tự động của Declarative Pipeline.

`checkout scm` sử dụng SCM Configuration đã được Jenkins cung cấp cho Pipeline.

Việc khai báo Checkout Stage riêng giúp kiểm soát:

- Thời điểm checkout.
- Workspace Cleanup.
- Console Output.
- Các thao tác trước và sau checkout.

### 7.4. Git Revision

Jenkins checkout Source Code theo Revision được SCM xác định cho Build.

Workspace có thể ở trạng thái Detached HEAD.

Điều này là bình thường đối với CI vì Jenkins cần build một Revision cụ thể, không cần phát triển Source Code trên Local Branch.

Kiểm tra Commit đang build:

```bash
git rev-parse HEAD
```

Lấy Short Commit Hash:

```bash
git rev-parse --short=7 HEAD
```

---

## 8. Workspace Management

Workspace là Working Directory được Jenkins cấp phát cho Job trên Agent.

Workspace của Dashboard trong Lab:

```text
/home/jenkins/agent/workspace/lacdau-dashboard/
```

Sau khi checkout:

```text
lacdau-dashboard/
└── shop/
    ├── backend/
    ├── auth-server/
    └── dash-board/
```

Do Application Repository được tổ chức dưới dạng nhiều Module, Jenkins checkout toàn bộ Repository nhưng chỉ build Dashboard.

### 8.1. Workspace Reuse

Jenkins không mặc định xóa Workspace sau mỗi Build.

Các Build tiếp theo có thể tái sử dụng:

- Git Repository.
- Generated Files.
- Build Outputs.
- Dependencies.
- Temporary Files.

Workspace Reuse có thể tăng tốc Build nhưng cũng có thể khiến Build thành công nhờ các File còn sót lại từ Build trước.

### 8.2. Clean Workspace

Lab sử dụng:

```groovy
deleteDir()
checkout scm
```

Mục đích là đảm bảo Build không phụ thuộc vào File được tạo từ lần chạy trước.

Trade-off:

| Clean Workspace | Reused Workspace |
|---|---|
| Giảm nguy cơ sử dụng File cũ | Build có thể nhanh hơn |
| Dễ phát hiện Dependency bị thiếu | Tận dụng Git Repository hiện có |
| Cần checkout lại Source Code | Có thể tồn tại Generated File cũ |

Clean Workspace không đồng nghĩa với việc xóa toàn bộ Cache của Agent.

Các Cache nằm ngoài Workspace vẫn có thể được giữ lại.

### 8.3. Working Directory

Sử dụng Jenkins `dir` Step để thực thi Command trong Module cụ thể:

```groovy
dir('shop/dash-board') {
    sh 'npm ci'
    sh 'npm run type-check'
}
```

Không nên giả định việc gọi `cd` trong một `sh` Step sẽ ảnh hưởng đến Step tiếp theo.

Ví dụ không đúng với mục đích duy trì Working Directory:

```groovy
sh 'cd shop/dash-board'
sh 'npm ci'
```

Mỗi `sh` Step có thể khởi tạo một Shell Process riêng.

---

## 9. Dependency Management

### 9.1. Install Dependencies

```groovy
stage('Install Dependencies') {
    steps {
        dir('shop/dash-board') {
            sh 'npm ci'
        }
    }
}
```

### 9.2. npm install vs npm ci

| Property | npm install | npm ci |
|---|---|---|
| Primary Use | Development | CI |
| Lockfile Required | No | Yes |
| Can Update Lockfile | Yes | No |
| Removes Existing node_modules | Not necessarily | Yes |
| Fails on package.json / lockfile mismatch | Not necessarily | Yes |

CI sử dụng `npm ci` để cài đặt Dependencies dựa trên Lockfile đã được commit.

Điều này giúp giảm sự khác biệt về Dependency Version giữa các Build.

Tuy nhiên, Lockfile không đảm bảo tuyệt đối Build có thể tái tạo giống hệt nhau nếu Node Version, Operating System, Native Dependencies hoặc Build Environment thay đổi.

### 9.3. Dependency Cache

NPM Cache và `node_modules` là hai khái niệm khác nhau.

```text
NPM Cache
└── Downloaded Package Data

Workspace
└── node_modules/
    └── Installed Dependencies
```

`npm ci` xóa `node_modules` trước khi cài đặt lại, nhưng vẫn có thể sử dụng NPM Cache để giảm thời gian download.

Kiểm tra Cache Location:

```bash
npm config get cache
```

Trong Lab, chưa thiết lập Dedicated Persistent Volume cho NPM Cache.

Workspace Persistence và Dependency Cache Persistence cần được xem xét riêng.

### 9.4. Dependency Vulnerabilities

Trong quá trình thực hành, NPM báo cáo một số Dependency Vulnerabilities.

Pipeline vẫn tiếp tục vì chưa cấu hình Security Audit Quality Gate.

Không tự động chạy:

```bash
npm audit fix --force
```

trong CI vì thao tác này có thể thay đổi Dependency Version và gây ra Breaking Changes.

Dependency Security Scanning là một phần có thể bổ sung sau.

---

## 10. Generated Files and Build Dependencies

### 10.1. Problem Encountered

Trong lần chạy CI trên Clean Workspace, Type Check thất bại:

```text
TS2304: Cannot find name 'calculateExpirationDate'
```

Nguyên nhân liên quan đến cơ chế Auto Import của Vite Plugins.

Project sử dụng Generated Type Declaration Files:

```text
auto-imports.d.ts
components.d.ts
```

Các File này không được commit vào Git Repository.

Trên Developer Environment, chúng có thể đã được tạo từ lần chạy Vite trước đó.

Trên Clean CI Workspace, các File này chưa tồn tại.

### 10.2. Solution

Tạo một bước Generate Types riêng trước Type Check.

File:

```text
scripts/generate-types.mjs
```

```javascript
import { createServer } from 'vite'

const server = await createServer({
  server: {
    middlewareMode: true,
    watch: null,
  },
})

await server.close()
```

Khai báo NPM Script:

```json
{
  "scripts": {
    "generate-types": "node scripts/generate-types.mjs"
  }
}
```

Jenkins Stage:

```groovy
stage('Generate Types') {
    steps {
        dir('shop/dash-board') {
            sh 'npm run generate-types'
        }
    }
}
```

### 10.3. Execution Order

```mermaid
flowchart LR
    A[Install Dependencies] --> B[Generate Types]
    B --> C[Type Check]
    C --> D[Unit Test]
    D --> E[Build Application]
```

Không nên thực thi các công việc song song nếu một công việc phụ thuộc vào Output của công việc còn lại.

### 10.4. Lessons Learned

- Developer Environment có thể chứa Hidden Build Dependencies.
- Clean Workspace giúp phát hiện các Dependency bị bỏ sót.
- Generated Files cần có cơ chế tạo lại rõ ràng.
- Build Order cần phản ánh Dependency Relationship giữa các công việc.
- Một ứng dụng chạy được trên máy Developer chưa chắc build được trong CI.

Giải pháp Generate Types đã hoạt động với Vite và Plugin Configuration hiện tại. Đây không phải cơ chế đảm bảo tương thích với mọi Vite Plugin hoặc phiên bản trong tương lai.

---

## 11. Quality Gates

Quality Gate là một điều kiện chất lượng cần được thỏa mãn trước khi Workflow tiếp tục.

Trong Lab, các Quality Gate chính là:

- Dependency Installation.
- Type Check.
- Unit Test.
- Application Build.

### 11.1. Exit Code

Shell Command trả về Exit Code sau khi thực thi.

Quy ước thông thường:

```text
0       Success
Non-zero Failure
```

Ví dụ:

```bash
npm run type-check

echo $?
```

Jenkins `sh` Step mặc định báo lỗi khi Command trả về Exit Code khác 0.

Nếu không có cơ chế xử lý lỗi bổ sung, các Stage tiếp theo sẽ không được thực thi.

### 11.2. Type Check

```groovy
stage('Type Check') {
    steps {
        dir('shop/dash-board') {
            sh 'npm run type-check'
        }
    }
}
```

Type Check xác nhận tính hợp lệ của TypeScript Types.

Type Check không thay thế Unit Test vì nó không kiểm chứng toàn bộ Business Logic hoặc Runtime Behavior.

### 11.3. Fail Fast

```mermaid
flowchart TD
    A[Checkout] --> B[Install Dependencies]
    B --> C[Type Check]
    C --> D{Passed?}
    D -->|Yes| E[Unit Test]
    D -->|No| F[Pipeline Failed]
    E --> G[Build Application]
```

Fail Fast giúp:

- Không lãng phí tài nguyên Build.
- Không tạo Docker Image từ Source Code không đạt Quality Gate.
- Không triển khai phiên bản đã biết có lỗi.

Không nên bỏ qua lỗi bằng `|| true` nếu Command đó thực sự là một Quality Gate bắt buộc.

---

## 12. Automated Testing

### 12.1. CI Test Mode

Test Framework trong Lab là Vitest.

Development Test Command có thể chạy dưới Watch Mode để theo dõi Source Code Changes.

CI cần Test Command:

- Chạy một lần.
- Có thể chạy không cần tương tác.
- Tự kết thúc.
- Trả về Exit Code phù hợp.

NPM Script:

```json
{
  "scripts": {
    "test:ci": "vitest run --reporter=default --reporter=junit --outputFile.junit=reports/unit-test.xml"
  }
}
```

### 12.2. Unit Test Stage

```groovy
stage('Unit Test') {
    steps {
        dir('shop/dash-board') {
            sh 'npm run test:ci'
        }
    }

    post {
        always {
            junit 'shop/dash-board/reports/unit-test.xml'
        }
    }
}
```

### 12.3. Test Result

Trong Lab, Dashboard có:

```text
Test Files: 1
Tests: 6
Passed: 6
Failed: 0
```

Test File:

```text
test/token-service.test.ts
```

Việc toàn bộ Unit Test thành công chỉ chứng minh các Test Case hiện có đã pass, không đảm bảo ứng dụng không còn lỗi.

---

## 13. Test Reports

### 13.1. Why Test Reports?

Console Output chỉ cung cấp thông tin dạng Text Log.

Structured Test Report cho phép Jenkins hiển thị:

- Total Tests.
- Passed Tests.
- Failed Tests.
- Skipped Tests.
- Test Duration.
- Failure Details.
- Test History và Trend.

### 13.2. JUnit XML Format

Vitest xuất Test Result dưới dạng JUnit XML.

```text
shop/dash-board/reports/unit-test.xml
```

JUnit XML là một Test Report Format phổ biến.

Không bắt buộc ứng dụng phải sử dụng Java hoặc JUnit Testing Framework mới có thể sử dụng định dạng này.

### 13.3. Post Conditions

```groovy
post {
    always {
        junit 'shop/dash-board/reports/unit-test.xml'
    }
}
```

`post` định nghĩa các hành động được thực hiện sau khi Stage hoặc Pipeline kết thúc.

Một số Post Conditions:

| Condition | Description |
|---|---|
| `always` | Thực thi bất kể kết quả |
| `success` | Khi thành công |
| `failure` | Khi thất bại |
| `unstable` | Khi kết quả là UNSTABLE |
| `aborted` | Khi bị hủy |
| `cleanup` | Thực hiện sau các Post Conditions khác |

Sử dụng `always` để cố gắng thu thập Test Report kể cả khi Test Command thất bại.

Nếu Test Report không được tạo, `junit` Step có thể báo lỗi. Lab không chủ động cho phép Empty Test Reports.

### 13.4. Jenkins Build Result

| Result | Meaning |
|---|---|
| SUCCESS | Workflow thành công |
| FAILURE | Workflow thất bại |
| UNSTABLE | Workflow hoàn thành nhưng có vấn đề về chất lượng |
| ABORTED | Workflow bị hủy |
| NOT_BUILT | Công việc không được build |

JUnit Publisher có thể đánh dấu Build là UNSTABLE khi phát hiện Test Failure.

Trong Lab, nếu `vitest run` trả về Exit Code khác 0, `sh` Step đã có thể khiến Build mang trạng thái FAILURE.

Test Report vẫn được thu thập thông qua `post { always { ... } }` nếu File tồn tại.

---

## 14. Build Parameters and Environment Variables

### 14.1. Build Parameters

Build Parameters cho phép người dùng cung cấp Input khi khởi chạy Pipeline.

```groovy
parameters {
    choice(
        name: 'BUILD_MODE',
        choices: ['homelab', 'production'],
        description: 'Vite build mode'
    )
}
```

Truy cập Parameter trong Groovy:

```groovy
params.BUILD_MODE
```

Truy cập Parameter được Jenkins cung cấp dưới dạng Environment Variable trong Shell:

```bash
$BUILD_MODE
```

### 14.2. Environment Variables

```groovy
environment {
    IMAGE_REPOSITORY = 'duongbd1997/lacdau-dashboard'
}
```

Environment Variables có thể được khai báo ở Pipeline-level hoặc Stage-level.

Pipeline-level Environment Variables có phạm vi sử dụng rộng hơn Stage-level Environment Variables.

Jenkins cũng cung cấp một số biến có sẵn:

| Variable | Description |
|---|---|
| `BUILD_NUMBER` | Build Number hiện tại |
| `JOB_NAME` | Job Name |
| `WORKSPACE` | Workspace Location |
| `BUILD_URL` | URL của Build |
| `NODE_NAME` | Node đang thực thi |

### 14.3. Parameters vs Environment Variables

Parameters là Input của Build.

Environment Variables là các giá trị được cung cấp cho Process trong Execution Environment.

Một Parameter có thể được Jenkins chuyển thành Environment Variable, nhưng hai khái niệm này không hoàn toàn giống nhau.

### 14.4. First Parameterized Build

Trong quá trình thực hành, lần Build đầu tiên sau khi thêm `parameters` vào Jenkinsfile vẫn được khởi chạy thông qua Build Now.

Khi đó, `BUILD_MODE` chưa có giá trị như mong đợi và Vite đã sử dụng Production Mode mặc định.

Sau khi Jenkins cập nhật Job Configuration, giao diện chuyển thành Build with Parameters.

Bài học:

- Không nên giả định Parameter luôn có giá trị trong lần chạy đầu tiên.
- Có thể sử dụng Default Value hoặc kiểm tra Input trước khi Build.
- Build Mode dùng để build ứng dụng phải nhất quán với Build Mode dùng để đặt Image Tag.

Ví dụ kiểm tra Input:

```bash
: "${BUILD_MODE:?BUILD_MODE is required}"
```

Hoặc sử dụng giá trị mặc định nếu phù hợp với Deployment Policy:

```bash
BUILD_MODE="${BUILD_MODE:-homelab}"
```

---

## 15. Build Application

### 15.1. Build Stage

```groovy
stage('Build Application') {
    steps {
        dir('shop/dash-board') {
            sh '''
                npm run build-only -- --mode "$BUILD_MODE"
            '''
        }
    }
}
```

Type Check đã được thực hiện ở Stage riêng nên Build Stage chỉ tập trung vào việc tạo Production Build Output.

### 15.2. Build Output

Vite tạo Build Output trong:

```text
shop/dash-board/dist/
```

Ví dụ:

```text
dist/
├── index.html
└── assets/
    ├── index-xxxxx.js
    └── index-xxxxx.css
```

Đây là Static Files có thể được phục vụ bởi Nginx.

Không cần Node.js Runtime để phục vụ ứng dụng Frontend đã build.

### 15.3. Build-time Configuration

Vite sử dụng Build Mode để lựa chọn Environment Configuration tương ứng.

Ví dụ:

```bash
npm run build-only -- --mode homelab
```

Các Environment Variables được sử dụng thông qua `import.meta.env` có thể được đưa trực tiếp vào JavaScript Bundle.

Do đó:

- Thay đổi Runtime Environment Variable của Nginx không mặc định thay đổi Frontend Bundle đã build.
- Thay đổi Frontend Configuration có thể yêu cầu build lại ứng dụng.
- Không được xem các biến `VITE_*` được đưa vào Client Bundle là Secret.

### 15.4. Build Once, Deploy Many

Một nguyên tắc phổ biến trong CI/CD là build Artifact một lần và triển khai cùng Artifact đó qua nhiều môi trường.

Tuy nhiên, ứng dụng hiện tại sử dụng Build-time Environment Configuration.

Vì vậy, Homelab Build và Production Build có thể tạo ra hai Artifact khác nhau.

Nếu muốn áp dụng Build Once, Deploy Many hoàn toàn, có thể cần thay đổi cách ứng dụng nhận Environment Configuration.

Đây không phải phạm vi refactor của Lab.

---

## 16. Artifact Management

### 16.1. Artifact

Artifact là Output được tạo ra từ Build Process và có thể được lưu trữ hoặc sử dụng ở các bước tiếp theo.

Ví dụ:

| Application | Artifact |
|---|---|
| Java | JAR hoặc WAR |
| Frontend | dist directory |
| Library | Package Archive |
| Containerized Application | Container Image |

Trong Lab có hai loại Output chính:

1. Frontend Build Artifact: `dist/`.
2. Deployable Container Image: Nginx Image chứa `dist/`.

### 16.2. Archive Artifacts

```groovy
stage('Archive Artifacts') {
    steps {
        archiveArtifacts(
            artifacts: 'shop/dash-board/dist/**',
            fingerprint: true
        )
    }
}
```

`archiveArtifacts` lưu Build Output để có thể truy cập lại sau khi Build kết thúc.

Artifact không còn phụ thuộc hoàn toàn vào Workspace hiện tại.

Với Artifact Manager mặc định của Jenkins, Artifact được lưu trong Jenkins Controller Storage.

### 16.3. Artifact Storage

Trong Lab, Artifact được lưu bên dưới:

```text
/var/jenkins_home/jobs/lacdau-dashboard/builds/
```

Ví dụ:

```text
builds/9/archive/shop/dash-board/dist/
```

Jenkins có thể sử dụng External Artifact Manager thay cho Local Controller Storage nếu được cấu hình.

### 16.4. Artifact Access

Artifact có thể được truy cập từ Jenkins UI hoặc URL:

```text
http://homelab.local:8080/job/lacdau-dashboard/lastSuccessfulBuild/artifact/
```

Phân biệt:

- `lastBuild`: Build gần nhất.
- `lastSuccessfulBuild`: Build gần nhất được Jenkins xem là thành công.

Build gần nhất không nhất thiết có Artifact hợp lệ.

### 16.5. Fingerprint

```groovy
fingerprint: true
```

Fingerprint giúp Jenkins theo dõi danh tính và lịch sử sử dụng của Artifact.

Jenkins Fingerprinting sử dụng MD5 để nhận diện nội dung File.

Fingerprint phục vụ Artifact Tracking, không phải cơ chế Security Signing hoặc Cryptographic Integrity Verification hiện đại.

### 16.6. Build Retention

Có thể giới hạn Build History và Artifact Retention:

```groovy
options {
    buildDiscarder(
        logRotator(
            numToKeepStr: '20',
            artifactNumToKeepStr: '10'
        )
    )
}
```

Mục đích:

- Kiểm soát Jenkins Storage.
- Giảm số lượng Artifact cũ.
- Tránh Build History tăng không giới hạn.

Build Retention không tự động xóa Docker Images trên Agent hoặc Container Registry.

### 16.7. Artifact vs Cache

| Artifact | Cache |
|---|---|
| Output của Build | Dữ liệu hỗ trợ tăng tốc Build |
| Có thể gắn với Build Number | Có thể tái sử dụng giữa nhiều Build |
| Có thể dùng để phân phối hoặc triển khai | Không phải Deployment Output |
| Cần quản lý Version và Retention | Có thể xóa và tạo lại |

---

## 17. Docker Image Build

### 17.1. Runtime-only Dockerfile

Dashboard Dockerfile:

```dockerfile
FROM nginx:alpine

COPY dist/ /usr/share/nginx/html/

COPY nginx.conf /etc/nginx/nginx.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

Jenkins chịu trách nhiệm:

- Install Dependencies.
- Generate Types.
- Type Check.
- Unit Test.
- Build Frontend.

Dockerfile chỉ đóng gói Build Output vào Runtime Image.

### 17.2. Runtime-only vs Multi-stage Build

| Runtime-only Dockerfile | Multi-stage Dockerfile |
|---|---|
| Build Application bên ngoài Docker | Build Application bên trong Docker |
| Có thể archive Artifact trực tiếp | Build Environment được mô tả trong Dockerfile |
| Tận dụng Agent Toolchain | Giảm phụ thuộc vào Agent Toolchain |
| Dễ tách CI Stage theo mục đích | Dễ đóng gói Build Workflow |

Cả hai phương pháp đều có thể được sử dụng trong CI/CD.

Lab lựa chọn Runtime-only Dockerfile để quan sát rõ từng CI Stage và tái sử dụng Artifact đã được kiểm thử.

### 17.3. Docker Build Context

Docker Build Command:

```bash
docker build -t "$IMAGE_NAME" .
```

Dấu `.` đại diện cho Build Context.

Docker Builder có thể truy cập các File được cung cấp trong Build Context.

Dockerfile không thể tùy ý `COPY` File từ bên ngoài Build Context thông thường.

### 17.4. Docker Ignore

File `.dockerignore`:

```dockerignore
*
!Dockerfile
!nginx.conf
!dist/
!dist/**
```

Sử dụng Allowlist Strategy để chỉ đưa các File cần thiết vào Build Context.

Không đưa vào Build Context:

- node_modules.
- Git History.
- Source Code không cần thiết.
- Test Reports.
- Environment Files.
- Temporary Files.

Trong Lab:

```text
dist: approximately 1.5 MB
node_modules: approximately 211 MB
```

Giới hạn Build Context giúp giảm dữ liệu cần xử lý và giảm nguy cơ vô tình đưa File nhạy cảm vào Docker Build.

### 17.5. Docker-out-of-Docker

Frontend Agent sử dụng Docker CLI và truy cập Docker Socket của Homelab:

```text
/var/run/docker.sock
```

Docker Build được thực thi bởi Docker Engine mà Agent kết nối đến.

```mermaid
flowchart TD
    A[Frontend Agent] --> B[Docker CLI]
    B --> C[Docker Socket]
    C --> D[Homelab Docker Engine]
    D --> E[Docker Image Storage]
    D --> F[Docker Build Cache]
```

Agent có Workspace riêng nhưng sử dụng chung Docker Engine với Homelab.

Docker CLI hoặc Buildx có thể cung cấp Build Context từ Agent Workspace cho Builder mà không cần mount toàn bộ Agent Workspace vào Host Filesystem.

Cần phân biệt Docker Build Context với Bind Mount:

```bash
docker run -v "$PWD:/app" ...
```

Bind Mount Source Path được Docker Daemon giải quyết trên Filesystem của Docker Host, không phải mặc định trên Filesystem của Docker Client.

### 17.6. Security Consideration

Quyền truy cập Docker Socket thường tương đương quyền kiểm soát Docker Host ở mức rất cao.

Việc Agent chạy dưới Non-root User không loại bỏ rủi ro này.

DooD phù hợp với Trusted Homelab trong phạm vi Lab, nhưng cần đánh giá lại khi sử dụng trong Shared hoặc Production CI Environment.

---

## 18. Image Versioning

### 18.1. Problem with latest

Sử dụng duy nhất Tag `latest` gây khó khăn khi:

- Xác định phiên bản đang chạy.
- Truy xuất Git Commit tương ứng.
- So sánh các Build.
- Rollback.
- Điều tra Deployment Failure.

`latest` chỉ là một Tag thông thường, không đảm bảo luôn trỏ đến phiên bản mới nhất.

### 18.2. Image Tag Convention

Lab sử dụng:

```text
<build-mode>-<build-number>-<short-commit>
```

Ví dụ:

```text
homelab-13-397b4bb
```

| Component | Value |
|---|---|
| Build Mode | homelab |
| Jenkins Build Number | 13 |
| Git Short Commit | 397b4bb |

Full Image Name:

```text
duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

### 18.3. Generate Image Tag

```groovy
script {
    def shortCommit = sh(
        script: 'git rev-parse --short=7 HEAD',
        returnStdout: true
    ).trim()

    def mode = params.BUILD_MODE ?: 'homelab'

    env.IMAGE_TAG = "${mode}-${env.BUILD_NUMBER}-${shortCommit}"

    env.IMAGE_NAME = "${env.IMAGE_REPOSITORY}:${env.IMAGE_TAG}"
}
```

`returnStdout: true` cho phép lấy Standard Output của Shell Command thay vì chỉ thực thi Command.

`trim()` loại bỏ Whitespace và Newline ở đầu hoặc cuối kết quả.

`script` Block cho phép sử dụng Groovy Logic trong Declarative Pipeline.

Các giá trị được gán vào `env` có thể được sử dụng bởi các Stage tiếp theo.

### 18.4. Build Docker Image Stage

```groovy
stage('Build Docker Image') {
    steps {
        dir('shop/dash-board') {
            script {
                def shortCommit = sh(
                    script: 'git rev-parse --short=7 HEAD',
                    returnStdout: true
                ).trim()

                def mode = params.BUILD_MODE ?: 'homelab'

                env.IMAGE_TAG = "${mode}-${env.BUILD_NUMBER}-${shortCommit}"

                env.IMAGE_NAME = "${env.IMAGE_REPOSITORY}:${env.IMAGE_TAG}"
            }

            sh '''
                echo "Building image: $IMAGE_NAME"

                docker build -t "$IMAGE_NAME" .

                docker image inspect "$IMAGE_NAME" \
                    --format 'Image ID: {{.Id}}'
            '''
        }
    }
}
```

### 18.5. Tag vs Digest

| Tag | Digest |
|---|---|
| Human-readable reference | Content-addressed reference |
| Có thể thay đổi | Xác định nội dung cụ thể |
| Dễ sử dụng khi vận hành | Phù hợp với yêu cầu Immutability |
| Ví dụ `homelab-13-397b4bb` | Ví dụ `sha256:...` |

Versioned Tag giúp Traceability nhưng không tự động đảm bảo Immutability.

Registry vẫn có thể cho phép ghi đè Tag.

Muốn xác định chính xác Image Content, có thể sử dụng Digest:

```text
repository@sha256:...
```

Lab sử dụng Versioned Tag để đơn giản hóa Deployment và Rollback.

---

## 19. Container Registry

Container Registry là hệ thống lưu trữ và phân phối Container Images.

Registry được sử dụng trong Lab:

```text
Docker Hub
```

Image Repository:

```text
duongbd1997/lacdau-dashboard
```

### 19.1. Registry Responsibilities

- Lưu Image Layers.
- Lưu Image Manifests.
- Quản lý Tags.
- Quản lý Access Permissions.
- Phân phối Image đến Deployment Environment.

### 19.2. Build and Deployment Separation

```mermaid
flowchart LR
    A[Jenkins Agent] -->|Build| B[Docker Image]
    B -->|Push| C[Container Registry]
    C -->|Pull| D[Deployment Host]
```

Deployment Host không cần:

- Application Source Code đầy đủ.
- Node.js.
- NPM.
- Frontend Build Toolchain.

Deployment Host chỉ cần Container Runtime, Deployment Configuration và quyền truy cập Image.

Trong Lab, Jenkins Agent và Deployment Host sử dụng chung Docker Engine, nhưng Workflow vẫn thực hiện Push và Pull qua Registry để mô phỏng sự phân tách giữa Build Environment và Runtime Environment.

### 19.3. Image Layers and Manifests

Container Image có thể bao gồm:

- Filesystem Layers.
- Image Configuration.
- Image Manifest.
- Image Index.

Registry có thể tái sử dụng các Layer đã tồn tại.

Khi Push Image, Docker có thể hiển thị:

```text
Layer already exists
```

Điều này không có nghĩa là toàn bộ Image Tag đã được Push thành công.

Docker vẫn cần quyền ghi Manifest hoặc Tag vào Repository.

### 19.4. Image Index and Platform

Trong quá trình thực hành, Docker Buildx tạo Image Index chứa:

- Linux AMD64 Image Manifest.
- Attestation Manifest.

Kiểm tra:

```bash
docker buildx imagetools inspect "$IMAGE_NAME"
```

Image Index Digest và Platform-specific Manifest Digest có thể khác nhau.

Không nên giả định mọi giá trị SHA256 được hiển thị bởi Docker đều đại diện cho cùng một loại Object.

---

## 20. Credentials Management

### 20.1. Docker Hub Credentials

Jenkins sử dụng Docker Hub Personal Access Token để Push Image.

Credential Configuration:

```text
Kind: Username with password
ID: dockerhub-credentials
Username: duongbd1997
Password: Docker Hub PAT
Scope: Global
```

PAT được cấp quyền cần thiết để đọc và ghi Image.

Không cần cấp quyền Delete nếu Pipeline không có trách nhiệm xóa Image.

### 20.2. Credential Binding

```groovy
withCredentials([
    usernamePassword(
        credentialsId: 'dockerhub-credentials',
        usernameVariable: 'DOCKERHUB_USERNAME',
        passwordVariable: 'DOCKERHUB_TOKEN'
    )
]) {
    // Steps
}
```

Jenkins cung cấp Credential dưới dạng Environment Variables trong phạm vi `withCredentials` Block.

Không khai báo PAT trực tiếp trong Jenkinsfile.

### 20.3. Temporary Docker Configuration

Docker Client thường lưu Authentication Configuration trong:

```text
$HOME/.docker/config.json
```

Lab sử dụng Temporary Docker Configuration:

```bash
export DOCKER_CONFIG="$(mktemp -d)"

trap 'rm -rf "$DOCKER_CONFIG"' EXIT
```

Mục đích:

- Không lưu Authentication lâu dài trong Agent Home.
- Giảm nguy cơ Credential tồn tại giữa các Build.
- Tách Authentication Configuration giữa các Execution.

`trap ... EXIT` thực hiện Cleanup khi Shell kết thúc theo các trường hợp thông thường.

Không đảm bảo Cleanup khi Process bị cưỡng chế kết thúc bằng SIGKILL hoặc Host gặp sự cố.

### 20.4. Docker Login

```bash
printf '%s' "$DOCKERHUB_TOKEN" | \
    docker login \
        --username "$DOCKERHUB_USERNAME" \
        --password-stdin
```

Sử dụng `--password-stdin` thay vì truyền Token trực tiếp dưới dạng Command-line Argument.

### 20.5. Shell Tracing

```bash
set +x
```

Vô hiệu hóa Shell Command Tracing trong đoạn xử lý Credential.

Jenkins Credential Masking giúp hạn chế việc hiển thị Secret trong Console Output.

Masking không phải Security Boundary tuyệt đối. Pipeline vẫn phải được tin cậy vì Pipeline Code có thể truy cập Credential được cung cấp cho nó.

### 20.6. Groovy String Interpolation

Nên để Shell xử lý Secret Environment Variables:

```groovy
sh '''
    printf '%s' "$DOCKERHUB_TOKEN"
'''
```

Ví dụ trên chỉ minh họa String Interpolation, không được sử dụng để in Token ra Console trong Pipeline thực tế.

Triple-single-quoted String không thực hiện Groovy String Interpolation.

Điều này giúp tránh đưa Secret trực tiếp vào Groovy-generated Command String.

---

## 21. Push Docker Image

```groovy
stage('Push Docker Image') {
    steps {
        withCredentials([
            usernamePassword(
                credentialsId: 'dockerhub-credentials',
                usernameVariable: 'DOCKERHUB_USERNAME',
                passwordVariable: 'DOCKERHUB_TOKEN'
            )
        ]) {
            sh '''
                set +x

                export DOCKER_CONFIG="$(mktemp -d)"

                trap 'rm -rf "$DOCKER_CONFIG"' EXIT

                printf '%s' "$DOCKERHUB_TOKEN" | \
                    docker login \
                        --username "$DOCKERHUB_USERNAME" \
                        --password-stdin

                docker push "$IMAGE_NAME"
            '''
        }
    }
}
```

Workflow:

```mermaid
flowchart TD
    A[Bind Jenkins Credentials] --> B[Create Temporary Docker Config]
    B --> C[Docker Login]
    C --> D[Docker Push]
    D --> E[Cleanup Docker Config]
    E --> F[CI Completed]
```

Nếu Push thất bại, CI chưa hoàn thành mặc dù Image đã được build thành công ở Local Docker Engine.

### Verification

Kiểm tra Image trên Docker Hub:

```text
https://hub.docker.com/r/duongbd1997/lacdau-dashboard/tags
```

Hoặc kiểm tra Remote Manifest:

```bash
docker buildx imagetools inspect \
    duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

---

## 22. Build Concurrency

Jenkins có thể thực thi nhiều Build đồng thời nếu Job Configuration và Executor Availability cho phép.

Đối với Pipeline có Deployment Stage, Concurrent Builds có thể gây ra:

- Hai phiên bản được triển khai đồng thời.
- Phiên bản cũ ghi đè phiên bản mới.
- Deployment State không nhất quán.
- Rollback sử dụng sai Previous Version.

Có thể vô hiệu hóa Concurrent Builds của cùng một Job:

```groovy
options {
    disableConcurrentBuilds()
}
```

Build tiếp theo sẽ chờ Build hiện tại hoàn thành.

Tuy nhiên, cấu hình này không ngăn:

- Một Jenkins Job khác deploy cùng ứng dụng.
- Người dùng deploy thủ công trên Host.
- Một hệ thống CI/CD khác thực hiện Deployment.

Muốn bảo vệ Runtime Environment giữa nhiều Deployment Process, cần Deployment Lock hoặc cơ chế điều phối bổ sung.

---

## 23. Complete CI Workflow

Reference Jenkinsfile được lưu tại:

```text
pipelines/dashboard.Jenkinsfile
```

Các Stage thuộc CI:

| Order | Stage | Output |
|---|---|---|
| 1 | Checkout | Application Source Code |
| 2 | Install Dependencies | node_modules |
| 3 | Generate Types | Type Declaration Files |
| 4 | Type Check | Type Validation Result |
| 5 | Unit Test | Test Result và JUnit XML |
| 6 | Build Application | dist directory |
| 7 | Archive Artifacts | Archived Build Output |
| 8 | Build Docker Image | Versioned Container Image |
| 9 | Push Docker Image | Published Container Image |

Các Stage phụ thuộc vào Output của Stage trước đó.

Không cần sử dụng Parallel Execution nếu các công việc có Dependency Relationship trực tiếp.

### Responsibility Separation

```mermaid
flowchart TD
    subgraph Jenkins
        A[Controller]
        B[Frontend Agent]
        A -->|Schedule and Coordinate| B
    end

    C[GitHub Repository] -->|Checkout| B
    B --> D[Install and Validate]
    D --> E[Test and Build]
    E --> F[Archive Artifact]
    F -->|Artifact Storage| A
    E --> G[Docker CLI]
    G --> H[Homelab Docker Engine]
    H --> I[Docker Image]
    I -->|Push| J[Docker Hub]
```

Controller điều phối Pipeline và quản lý Build Metadata.

Agent thực thi các Build Steps.

Docker Engine thực hiện các thao tác Container và Image.

Registry lưu trữ Deployable Image.

---

## 24. Problems Encountered During the Lab

| Problem | Cause | Resolution |
|---|---|---|
| Type Check thất bại trên Clean Workspace | Generated Type Files chưa tồn tại | Thêm Generate Types Stage |
| Build Mode không đúng ở lần chạy đầu | Parameter Configuration chưa được cập nhật trước khi Build bắt đầu | Sử dụng Build with Parameters và kiểm tra Input |
| Dependency Vulnerability Warnings | Dependency Versions hiện tại | Ghi nhận, chưa triển khai Security Gate |
| Docker Push bị từ chối trên Homelab Shell | Chưa có Authentication hợp lệ | Sử dụng Jenkins Credentials |
| Agent nhìn thấy Image được build trên Host | Shared Docker Engine | Xác nhận hành vi DooD |
| Image Index Digest khác Manifest Digest | Image có nhiều loại Manifest | Kiểm tra bằng Buildx Imagetools |

### Main Lessons

Clean CI Environment giúp phát hiện các vấn đề mà Developer Environment có thể che giấu.

Build Failure không nhất thiết xuất phát từ Application Business Logic. Nó có thể đến từ:

- Build Environment.
- Missing Generated Files.
- Dependency Management.
- Credentials.
- Configuration.
- Execution Order.
- Toolchain Compatibility.

---

## 25. Troubleshooting

### Check Agent Toolchain

```bash
docker compose exec frontend-agent sh -c '
    java -version
    git --version
    node --version
    npm --version
    docker version
'
```

### Check Agent Workspace

```bash
docker compose exec frontend-agent \
    ls -la /home/jenkins/agent/workspace/
```

### Check Docker Socket Permission

```bash
docker compose exec frontend-agent sh -c '
    id
    ls -ln /var/run/docker.sock
    docker ps
'
```

### Check Local Images

```bash
docker image ls duongbd1997/lacdau-dashboard
```

### Check Remote Image

```bash
docker buildx imagetools inspect \
    duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

### Check Git Revision

Trong Jenkins Workspace:

```bash
git rev-parse HEAD

git status --short
```

### Check Generated Types

Trong Dashboard Working Directory:

```bash
ls -l auto-imports.d.ts components.d.ts
```

### Check Test Report

```bash
ls -l reports/unit-test.xml
```

### Check Build Artifact

```bash
du -sh dist/

find dist/ -type f
```

---

## 26. Verification Results

Các chức năng đã được thực hành và kiểm chứng trong Lab:

- [x] Pipeline as Code từ Private Git Repository.
- [x] SSH Deploy Key Authentication.
- [x] Frontend Agent Allocation.
- [x] Source Code Checkout.
- [x] Clean Workspace Build.
- [x] NPM Dependency Installation.
- [x] Generated Type Declaration.
- [x] Type Check.
- [x] Automated Unit Testing.
- [x] JUnit Test Report.
- [x] Parameterized Build.
- [x] Frontend Application Build.
- [x] Artifact Archiving.
- [x] Artifact Fingerprinting.
- [x] Docker Image Build.
- [x] Versioned Image Tag.
- [x] Docker Hub Authentication.
- [x] Docker Image Push.
- [x] Shared Docker Image Storage Verification.

---

## 27. Scope and Limitations

Lab tập trung vào Jenkins CI Workflow cho một Frontend Application thực tế.

Những nội dung chưa được triển khai hoặc chưa được kiểm chứng đầy đủ:

- GitHub Webhook Trigger.
- SCM Polling.
- Multibranch Pipeline.
- Pull Request Validation.
- Selective Build trong Monorepo.
- Parallel Test Execution.
- Dedicated Dependency Cache.
- Backend Maven Pipeline.
- PostgreSQL Integration Testing.
- Code Coverage Quality Gate.
- Static Code Analysis với SonarQube.
- Automated Dependency Security Scanning.
- Container Vulnerability Scanning.
- Image Signing.
- Registry-enforced Immutable Tags.
- Automated Docker Image Retention.
- Jenkins Shared Library.
- Dynamic hoặc Ephemeral Build Agents.

Pipeline hiện tại được khởi chạy thủ công.

Do đó, Lab đã kiểm chứng Automated CI Workflow nhưng chưa hoàn thiện cơ chế tự động kích hoạt CI mỗi khi Source Code thay đổi.

Các nội dung trên có thể được bổ sung trong Project thực tế khi có yêu cầu, không bắt buộc phải mở rộng Lab hiện tại.

---

## 28. Summary

Continuous Integration không chỉ là việc thực thi một Build Command.

Một CI Pipeline cần quản lý toàn bộ quá trình chuyển đổi từ Source Code thành một Artifact có thể kiểm chứng và triển khai.

```text
Source Code
    ↓
Dependency Installation
    ↓
Code Validation
    ↓
Automated Testing
    ↓
Application Build
    ↓
Artifact Management
    ↓
Container Image Build
    ↓
Container Registry
```

Các nguyên tắc quan trọng:

1. Pipeline Definition cần được quản lý bằng Version Control.
2. Build Environment cần được chuẩn bị rõ ràng.
3. Workspace không nên che giấu Missing Dependencies.
4. Quality Gates cần ngăn Artifact lỗi đi tiếp.
5. Build Outputs cần có khả năng truy xuất nguồn gốc.
6. Credentials cần được quản lý bên ngoài Source Code.
7. Build Environment và Runtime Environment nên được phân tách.
8. CI Pipeline cần tạo ra Artifact có thể sử dụng bởi nhiều Deployment Mechanism.

Kết quả cuối cùng của CI là một Versioned Container Image đã được build từ Source Code vượt qua các Quality Gate hiện có và được lưu trên Container Registry.

Image này có thể được triển khai bằng Docker Compose, Kubernetes, Helm hoặc các Container Deployment Platform khác.

Phần tiếp theo:

`03-continuous-delivery.md`