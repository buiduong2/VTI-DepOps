# 04 — Deployment Failure Handling & Automatic Rollback

## 1. Objectives

Mục tiêu của phần này là xây dựng Deployment Workflow có khả năng phát hiện lỗi và khôi phục phiên bản ứng dụng trước đó khi Deployment thất bại.

Các kiến thức chính:

- Deployment Failure.
- Failure Detection.
- Failure Boundary.
- Last Known Good Version.
- Deployment State Consistency.
- Bash Exit Code.
- Bash Error Handling.
- Automatic Rollback.
- Failure Injection.
- Recovery Verification.
- Deployment Concurrency.
- Recovery Time.
- Rollback Limitations.

Lab sử dụng Jenkins, Bash, Docker Compose và Docker Hub để triển khai và kiểm chứng Automatic Rollback trên Lacdau Dashboard.

---

## 2. Why Rollback Is Necessary

Một CI Pipeline thành công không đảm bảo ứng dụng sẽ hoạt động chính xác sau khi Deployment.

Application có thể vượt qua:

- Type Check.
- Unit Test.
- Application Build.
- Docker Image Build.
- Registry Push.

Nhưng vẫn thất bại tại Runtime Environment.

Một số nguyên nhân:

- Runtime Configuration không hợp lệ.
- Environment Variables bị thiếu.
- Network Configuration không chính xác.
- Application không thể kết nối Database.
- Container không thể khởi động.
- Healthcheck thất bại.
- Application không tương thích với External Dependencies.
- Runtime Behavior không được bao phủ bởi Unit Test.

CI xác nhận Artifact vượt qua các điều kiện kiểm tra đã được định nghĩa.

CD cần xác nhận Artifact có thể hoạt động trong Deployment Environment.

### Deployment Without Rollback

```mermaid
flowchart TD
    A[Version A Running]
    A --> B[Deploy Version B]
    B --> C[Remove Version A Container]
    C --> D[Start Version B]
    D --> E{Application Healthy?}
    E -->|Yes| F[Deployment Successful]
    E -->|No| G[Deployment Failed]
    G --> H[Application Unavailable]
```

Nếu không có Recovery Mechanism, Deployment Failure có thể khiến ứng dụng ngừng hoạt động cho đến khi có người xử lý thủ công.

### Deployment With Rollback

```mermaid
flowchart TD
    A[Version A Running]
    A --> B[Deploy Version B]
    B --> C{Application Healthy?}
    C -->|Yes| D[Persist Version B]
    C -->|No| E[Restore Version A]
    E --> F{Recovery Verified?}
    F -->|Yes| G[Application Restored]
    F -->|No| H[Manual Recovery Required]
```

Rollback giúp giảm thời gian ứng dụng ở trạng thái không hoạt động sau một Deployment Failure.

---

## 3. Rollback Fundamentals

### 3.1. Rollback

Rollback là quá trình đưa hệ thống trở về một trạng thái trước đó sau khi một thay đổi thất bại hoặc không còn phù hợp.

Trong Lab, Rollback bao gồm:

- Khôi phục Container Image trước đó.
- Khởi động lại Dashboard Container nếu cần.
- Chờ Container đạt trạng thái healthy.
- Thực hiện Smoke Test.
- Khôi phục Persisted Deployment Version.

### 3.2. Manual Rollback

Operator chủ động chọn và triển khai phiên bản cũ.

Ví dụ:

```bash
./scripts/deploy-dashboard.sh homelab-13-397b4bb
```

Manual Rollback yêu cầu người vận hành:

- Phát hiện Deployment Failure.
- Xác định phiên bản cần khôi phục.
- Thực hiện Deployment.
- Kiểm tra kết quả.

### 3.3. Automatic Rollback

Deployment Automation tự động phát hiện lỗi và thực hiện Recovery.

Không cần Operator trực tiếp chạy lại Deployment Command trong Failure Scenario đã được xử lý.

### 3.4. Roll Forward

Roll Forward là phương pháp sửa lỗi bằng cách triển khai một phiên bản mới hơn thay vì quay lại phiên bản cũ.

Ví dụ:

```text
Version A: Stable
Version B: Broken
Version C: Fixed
```

Rollback:

```text
A → B → A
```

Roll Forward:

```text
A → B → C
```

| Rollback | Roll Forward |
|---|---|
| Khôi phục phiên bản trước | Triển khai phiên bản sửa lỗi |
| Có thể phục hồi nhanh | Cần chuẩn bị bản sửa lỗi |
| Phụ thuộc khả năng tương thích ngược | Có thể phù hợp với thay đổi không thể đảo ngược |
| Không giải quyết nguyên nhân gốc | Có thể giải quyết nguyên nhân gốc |

Lab lựa chọn Automatic Rollback vì Dashboard là Stateless Frontend Application và không thực hiện Database Migration trong Deployment.

---

## 4. Last Known Good Version

### 4.1. Definition

Last Known Good Version là phiên bản gần nhất đã được xác nhận hoạt động đúng theo các Verification Criteria của hệ thống.

Không nên mặc định:

- Image gần nhất được build là Last Known Good.
- Image gần nhất được push là Last Known Good.
- Container đang chạy là Last Known Good.
- Image có Build Number lớn nhất là Last Known Good.

Một Image có thể đã được triển khai nhưng chưa vượt qua Healthcheck hoặc Smoke Test.

### 4.2. Current Lab Version

Phiên bản được sử dụng làm Last Known Good trong Rollback Test:

```text
duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

Các điều kiện đã được kiểm chứng:

- Container đang chạy.
- Docker Health State là healthy.
- HTTP Smoke Test thành công.
- Persisted Deployment Version khớp với Running Image.

### 4.3. Verify Running Image

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{.Config.Image}}'
```

### 4.4. Verify Persisted Version

```bash
grep '^DASHBOARD_IMAGE=' .env
```

### 4.5. Verify Health State

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{.State.Health.Status}}'
```

### 4.6. Verify Application Access

```bash
curl --fail http://localhost:5173/ \
    > /dev/null
```

### 4.7. Verification Criteria

```text
Running Image
    =
Persisted Image

Container Health
    =
healthy

Smoke Test
    =
Success
```

Trong phạm vi Lab, các điều kiện trên được sử dụng để xác định phiên bản có thể dùng cho Rollback.

Đây không phải bảo đảm toàn bộ Business Functionality hoạt động chính xác.

---

## 5. Deployment State Model

### 5.1. State Components

Deployment Workflow quản lý ba Image References chính:

| State | Responsibility |
|---|---|
| Previous Image | Phiên bản trước khi Deployment bắt đầu |
| Target Image | Phiên bản đang được yêu cầu triển khai |
| Persisted Image | Phiên bản được lưu trong Runtime Configuration |

Ngoài ra, cần quan sát Actual Runtime State thông qua Docker.

### 5.2. Successful Deployment

| Phase | Running Image | Persisted Image |
|---|---|---|
| Initial State | A | A |
| Pull Target | A | A |
| Update Container | B | A |
| Verify Target | B | A |
| Persist Target | B | B |

### 5.3. Failed Deployment With Rollback

| Phase | Running Image | Persisted Image |
|---|---|---|
| Initial State | A | A |
| Pull Target | A | A |
| Update Container | B | A |
| Verification Failed | B | A |
| Rollback | A | A |
| Recovery Verified | A | A |

### 5.4. State Consistency

Deployment chỉ được xem là hoàn thành khi Runtime State và Persisted State nhất quán, đồng thời phiên bản tương ứng vượt qua Verification Criteria.

Rollback cũng cần đạt điều kiện tương tự.

Không nên chỉ khôi phục Container mà bỏ qua Runtime Configuration.

Nếu `.env` vẫn trỏ đến phiên bản lỗi, lần chạy Docker Compose tiếp theo có thể triển khai lại phiên bản đó.

---

## 6. Failure Boundaries

### 6.1. Definition

Failure Boundary xác định phạm vi mà một Failure có thể ảnh hưởng đến hệ thống và cần thực hiện Recovery.

Không phải mọi Failure đều yêu cầu Rollback.

Điều quan trọng là xác định Runtime State đã bị thay đổi hay chưa.

### 6.2. Failure Before Runtime Mutation

Ví dụ:

- Image Tag không hợp lệ.
- Previous State không nhất quán.
- Previous Application không healthy.
- Target Image không tồn tại.
- Registry Authentication thất bại.
- Image Pull thất bại.

Trong các trường hợp này, Deployment nên dừng trước khi thay đổi Runtime Container.

Không cần Rollback nếu phiên bản đang chạy chưa bị tác động.

### 6.3. Failure After Runtime Mutation

Ví dụ:

- Docker Compose Update thất bại sau khi bắt đầu thay thế Container.
- Container không thể khởi động.
- Healthcheck thất bại.
- Smoke Test thất bại.
- Persist Deployment Version thất bại.

Runtime State có thể đã bị thay đổi.

Deployment Workflow cần cố gắng khôi phục Previous Version.

### 6.4. Failure Handling Matrix

| Failure | Runtime May Be Changed | Rollback |
|---|---|---|
| Invalid Image Tag | No | No |
| Previous State Invalid | No | No |
| Registry Authentication Failed | No | No |
| Image Pull Failed | No | No |
| Container Update Failed | Yes | Yes |
| Healthcheck Failed | Yes | Yes |
| Smoke Test Failed | Yes | Yes |
| Persist Version Failed | Yes | Yes |
| Rollback Failed | Yes | Manual Recovery |

### 6.5. Workflow

```mermaid
flowchart TD
    A[Validate Input]
    A --> B[Verify Previous State]
    B --> C[Pull Target Image]
    C --> D{Pull Successful?}
    D -->|No| E[Exit Failure Without Rollback]
    D -->|Yes| F[Update Runtime Container]
    F --> G[Healthcheck]
    G --> H[Smoke Test]
    H --> I[Persist Version]
    I --> J[Deployment Successful]
    F -->|Failure| K[Rollback]
    G -->|Failure| K
    H -->|Failure| K
    I -->|Failure| K
```

---

## 7. Deployment Script Refactoring

### 7.1. Initial Implementation

Deployment Script ban đầu thực hiện các Command theo thứ tự tuyến tính:

```bash
docker compose pull dashboard

docker compose up -d dashboard

curl --fail http://localhost:5173/

sed -i "..." .env
```

Cách này đủ cho Happy Path nhưng khó tái sử dụng khi cần Recovery.

Nếu bổ sung Rollback bằng cách copy toàn bộ Deployment Logic, Script có thể chứa nhiều đoạn Command giống nhau.

### 7.2. Functional Decomposition

Deployment Logic được chia thành các Function có trách nhiệm riêng:

```text
validate_image_tag()
get_running_image()
pull_image()
deploy_image()
smoke_test()
persist_version()
main()
```

Sau đó bổ sung logic:

```text
Verify Previous State
Rollback Previous Version
```

Tên Function trong phần giải thích có thể khác với Reference Implementation cuối cùng.

### 7.3. Responsibility Separation

| Function | Responsibility |
|---|---|
| validate_image_tag | Validate Deployment Input |
| get_running_image | Read Actual Runtime Version |
| pull_image | Download Target Image |
| deploy_image | Update Container and Wait |
| smoke_test | Verify HTTP Access |
| persist_version | Save Deployment State |
| Previous State Verification | Validate Recovery Candidate |
| Rollback | Restore Previous Version |
| main | Coordinate Deployment Workflow |

### 7.4. Reusable Deployment Operation

```bash
deploy_image() {
    local image="$1"

    echo "=== Update Container ==="

    DASHBOARD_IMAGE="$image" \
        docker compose up -d \
            --no-deps \
            --pull never \
            --wait \
            --wait-timeout 60 \
            dashboard
}
```

Function có thể được sử dụng cho cả Deployment và Rollback.

Deployment:

```bash
deploy_image "$target_image"
```

Rollback:

```bash
deploy_image "$previous_image"
```

Sự khác biệt nằm ở Input, không nằm ở Container Update Logic.

### 7.5. Benefits

- Tránh Duplicate Deployment Logic.
- Tách các trách nhiệm nhỏ.
- Dễ kiểm thử từng Operation.
- Dễ xác định Failure Boundary.
- Dễ bổ sung Error Handling.
- Đảm bảo Deployment và Rollback sử dụng cùng cơ chế kiểm tra.

---

## 8. Bash Fundamentals for Deployment Automation

### 8.1. Function

```bash
deploy_image() {
    local image="$1"

    echo "$image"
}
```

Gọi Function:

```bash
deploy_image "repository:version"
```

Bash Function nhận Arguments thông qua Positional Parameters.

```text
$1 — First Argument
$2 — Second Argument
$@ — All Arguments
$# — Number of Arguments
```

### 8.2. Local Variables

```bash
local image="$1"
```

`local` giới hạn phạm vi Variable trong Function và các Function được gọi từ nó theo cơ chế Dynamic Scoping của Bash.

Nên sử dụng Local Variables để giảm việc thay đổi Global State ngoài ý muốn.

### 8.3. Function Return Value

Bash Function trả về Exit Status.

```bash
validate_input() {
    if [[ -z "$1" ]]; then
        return 1
    fi

    return 0
}
```

Khác với Java hoặc JavaScript, `return` trong Bash không được sử dụng để trả về một String hoặc Object tùy ý.

### 8.4. Returning Data Through Standard Output

```bash
get_running_image() {
    docker inspect lacdau-runtime-dashboard-1 \
        --format '{{.Config.Image}}'
}
```

Lấy kết quả:

```bash
previous_image="$(get_running_image)"
```

Command Substitution lấy Standard Output của Command hoặc Function.

Cần tránh in Debug Log vào Standard Output của Function được sử dụng để trả về dữ liệu.

Có thể sử dụng Standard Error cho Diagnostic Messages:

```bash
echo "Unable to inspect container" >&2
```

### 8.5. Standard Streams

| Stream | File Descriptor | Responsibility |
|---|---|---|
| stdin | 0 | Input |
| stdout | 1 | Normal Output |
| stderr | 2 | Error and Diagnostic Output |

Ví dụ:

```bash
echo "Deployment failed" >&2
```

Hoặc bỏ qua Normal Output:

```bash
curl --fail http://localhost:5173/ \
    > /dev/null
```

Error Output vẫn có thể được hiển thị trong Jenkins Console.

---

## 9. Bash Strict Mode

Deployment Script sử dụng:

```bash
#!/usr/bin/env bash

set -euo pipefail
```

### 9.1. set -e

Yêu cầu Shell thoát khi một Command thất bại trong những Execution Context phù hợp.

Ví dụ:

```bash
set -e

docker compose pull dashboard

docker compose up -d dashboard
```

Nếu Pull thất bại, Script thông thường sẽ dừng trước khi chạy Command tiếp theo.

Tuy nhiên, `set -e` không phải cơ chế Exception Handling hoàn chỉnh.

### 9.2. set -u

Báo lỗi khi truy cập Unset Variable trong những trường hợp áp dụng.

Ví dụ:

```bash
set -u

echo "$IMAGE_TAG"
```

Nếu `IMAGE_TAG` chưa được khai báo, Script có thể thất bại.

Có thể cung cấp Default Value:

```bash
mode="${BUILD_MODE:-homelab}"
```

Hoặc yêu cầu Input bắt buộc:

```bash
tag="${1:?Image tag is required}"
```

### 9.3. pipefail

Mặc định, Exit Status của Pipeline thường là Exit Status của Command cuối cùng.

Ví dụ:

```bash
command_a | command_b
```

Nếu `command_a` thất bại nhưng `command_b` thành công, lỗi có thể không được phản ánh trong Pipeline Exit Status.

Với:

```bash
set -o pipefail
```

Pipeline trả về trạng thái thất bại nếu một Command trong Pipeline thất bại, theo quy tắc của Bash.

### 9.4. Strict Mode Limitations

Strict Mode giúp phát hiện lỗi nhưng không tự động:

- Rollback Runtime State.
- Cleanup mọi Temporary Resource.
- Khôi phục Database.
- Xử lý mọi Signal.
- Đảm bảo Transactional Behavior.
- Xử lý lỗi đúng trong mọi Conditional Context.

Deployment Script vẫn cần Error Handling rõ ràng.

---

## 10. Exit Code and Failure Propagation

### 10.1. Exit Code

Quy ước thông thường:

```text
0        Success
Non-zero Failure
```

Kiểm tra Exit Code của Command vừa thực thi:

```bash
./scripts/deploy-dashboard.sh homelab-13-397b4bb

echo "$?"
```

Cần đọc `$?` ngay sau Command cần kiểm tra vì Command tiếp theo sẽ thay đổi giá trị này.

### 10.2. Exit Code Propagation

```mermaid
flowchart TD
    A[Docker Compose]
    A -->|Exit Status| B[Bash Function]
    B -->|Exit Status| C[Deployment Script]
    C -->|Remote Exit Status| D[SSH Client]
    D -->|Exit Status| E[Jenkins sh Step]
    E --> F[Jenkins Build Result]
```

Đây là cơ chế kết nối Failure Detection từ Runtime Environment đến Jenkins.

Jenkins không cần đọc toàn bộ Console Log để suy luận Deployment thành công hay thất bại.

### 10.3. Jenkins sh Step

```groovy
sh './scripts/deploy-dashboard.sh some-tag'
```

Mặc định, `sh` Step báo lỗi nếu Command trả về Exit Code khác 0.

Có thể lấy Exit Status thay vì tự động báo lỗi:

```groovy
def status = sh(
    script: './scripts/deploy-dashboard.sh some-tag',
    returnStatus: true
)

if (status != 0) {
    error("Deployment failed: ${status}")
}
```

Lab không cần sử dụng `returnStatus` trong Deployment Stage vì Deployment Script đã chịu trách nhiệm Recovery và trả về kết quả phù hợp.

---

## 11. Explicit Error Handling

### 11.1. Conditional Execution

```bash
if deploy_image "$target_image"; then
    echo "Container update successful"
else
    echo "Container update failed" >&2
fi
```

Conditional Execution cho phép Script xử lý Failure thay vì kết thúc ngay lập tức.

### 11.2. AND Operator

```bash
deploy_image "$target_image" &&
    smoke_test &&
    persist_version "$target_image"
```

Command tiếp theo chỉ được thực thi nếu Command trước thành công.

Đây là Short-circuit Evaluation.

### 11.3. OR Operator

```bash
deploy_image "$target_image" || {
    echo "Deployment failed" >&2
    return 1
}
```

Block bên phải chỉ được thực thi nếu Command bên trái thất bại.

### 11.4. set -e Inside Conditional Context

Cần đặc biệt chú ý khi Function được gọi trong `if`, `&&` hoặc `||`.

Ví dụ:

```bash
set -e

deploy() {
    false
    echo "Deployment completed"
}

if deploy; then
    echo "Success"
fi
```

Trong trường hợp này, Bash có thể không áp dụng `set -e` cho các Command bên trong Function theo cách người viết mong đợi.

Function có thể tiếp tục chạy sau `false`.

Command `echo` cuối cùng thành công khiến Function trả về Exit Status 0.

### 11.5. Explicit Failure Propagation

Nên kiểm tra các Operation quan trọng một cách rõ ràng:

```bash
deploy() {
    docker compose up -d dashboard || return $?

    smoke_test || return $?

    persist_version "$1" || return $?
}
```

Không chỉ phụ thuộc vào Strict Mode để xử lý Failure.

### 11.6. Preserve Original Exit Code

```bash
if deploy_image "$target_image"; then
    echo "Deployment successful"
else
    local status=$?

    echo "Deployment failed: $status" >&2

    return "$status"
fi
```

Cần lưu Exit Status trước khi thực thi các Command Logging hoặc Recovery khác.

### 11.7. Negated Conditions

Cần cẩn thận với:

```bash
if ! deploy_image "$target_image"; then
    status=$?
fi
```

Trong block này, `$?` có thể là Exit Status của biểu thức đã bị đảo ngược bởi `!`, không còn là Exit Status ban đầu của `deploy_image`.

Nếu cần giữ nguyên Failure Status, nên sử dụng cấu trúc `if ... else` phù hợp.

---

## 12. Previous State Verification

### 12.1. Why Verify Before Deployment?

Automatic Rollback chỉ có ý nghĩa nếu có một Recovery Candidate hợp lệ.

Nếu phiên bản trước đó đã bị lỗi, Rollback có thể chỉ khôi phục một trạng thái không hoạt động.

Trước khi triển khai Target Image, cần xác định Previous Version.

### 12.2. Verification Workflow

```mermaid
flowchart TD
    A[Read Running Image]
    A --> B[Read Persisted Version]
    B --> C{Versions Match?}
    C -->|No| F[Abort Deployment]
    C -->|Yes| D[Verify Container Health]
    D --> E[Smoke Test]
    E -->|Failure| F
    E -->|Success| G[Previous State Accepted]
```

### 12.3. Recovery Image Availability

Rollback sử dụng Previous Image đã có trên Local Docker Engine.

Kiểm tra:

```bash
docker image inspect "$previous_image" \
    > /dev/null
```

Nếu Previous Image không còn tồn tại, cần có một Recovery Policy phù hợp.

Ví dụ:

- Pull lại Image từ Registry.
- Sử dụng Artifact đã lưu.
- Dừng Deployment trước khi thay đổi Runtime State.

Lab ưu tiên giữ Previous Image tại Local Docker Engine để Recovery không phụ thuộc hoàn toàn vào Registry Availability.

### 12.4. Initial Deployment

Nếu chưa có Previous Container, hệ thống không có Last Known Good Version để Rollback.

First Deployment cần một Workflow riêng hoặc cơ chế cho phép triển khai mà không có Recovery Candidate.

Lab tập trung vào việc cập nhật một Dashboard đang hoạt động.

Không giả định Deployment Script hiện tại hỗ trợ đầy đủ First Deployment.

---

## 13. Automatic Rollback Design

### 13.1. Deployment Workflow

```mermaid
flowchart TD
    A[Validate Target Image Tag]
    A --> B[Verify Previous State]
    B --> C[Capture Previous Image]
    C --> D[Pull Target Image]
    D --> E[Deploy Target Image]
    E --> F[Wait for Healthy]
    F --> G[Smoke Test]
    G --> H[Persist Target Version]
    H --> I[Exit 0]

    E -->|Failure| R[Rollback]
    F -->|Failure| R
    G -->|Failure| R
    H -->|Failure| R

    R --> S[Deploy Previous Image]
    S --> T[Wait for Healthy]
    T --> U[Smoke Test]
    U --> V[Persist Previous Version]
    V --> W[Exit Non-zero]

    S -->|Failure| X[Manual Recovery Required]
    T -->|Failure| X
    U -->|Failure| X
    V -->|Failure| X
```

### 13.2. Rollback Operation

Rollback cần thực hiện cùng các bước kiểm tra như Deployment thông thường.

Ví dụ minh họa:

```bash
rollback() {
    local previous_image="$1"

    echo "=== Rollback Started ==="

    echo "Restoring image: $previous_image"

    deploy_image "$previous_image" || return $?

    smoke_test || return $?

    persist_version "$previous_image" || return $?

    echo "=== Rollback Successful ==="
}
```

Không nên chỉ chạy `docker compose up` rồi mặc định Rollback thành công.

Recovery cần được kiểm chứng.

### 13.3. Reuse Deployment Functions

```text
deploy_image(target_image)
    ↓
smoke_test()
    ↓
persist_version(target_image)
```

Nếu thất bại:

```text
deploy_image(previous_image)
    ↓
smoke_test()
    ↓
persist_version(previous_image)
```

Deployment và Rollback có thể sử dụng chung các Operation.

Orchestration Logic quyết định Image nào cần được triển khai.

### 13.4. Avoid Recursive Rollback

Rollback không nên tự động gọi lại toàn bộ Deployment Workflow nếu điều đó có thể tạo ra vòng lặp:

```text
Deploy B Failed
    ↓
Deploy A Failed
    ↓
Deploy B Failed
    ↓
Deploy A Failed
```

Rollback cần có Failure Boundary riêng.

Nếu Recovery thất bại, Script nên dừng và yêu cầu Manual Recovery thay vì tiếp tục lặp vô hạn.

---

## 14. Deployment Orchestration

Ví dụ minh họa cấu trúc Error Handling:

```bash
main() {
    local tag="${1:?Image tag is required}"

    validate_image_tag "$tag" || return $?

    local target_image="${IMAGE_REPOSITORY}:${tag}"

    local previous_image

    previous_image="$(get_running_image)" || return $?

    # Verify previous state before continuing.
    # Check persisted version, health and recovery image.

    pull_image "$target_image" || return $?

    if deploy_image "$target_image" &&
        smoke_test &&
        persist_version "$target_image"; then

        echo "=== Deployment Successful ==="

        return 0
    else
        local deployment_status=$?

        echo "=== Deployment Failed ===" >&2

        if rollback "$previous_image"; then
            echo "Previous version restored successfully"
        else
            echo "Rollback failed. Manual recovery required." >&2
        fi

        return "$deployment_status"
    fi
}
```

Đây là Reference Pattern giải thích cách điều phối Deployment và Rollback, không phải bản sao đầy đủ của Deployment Script cuối cùng.

Implementation thực tế được lưu tại:

```text
deployment/scripts/deploy-dashboard.sh
```

### Main Design Principle

Các Function nhỏ thực hiện từng Operation.

Function `main` chịu trách nhiệm:

- Execution Order.
- Failure Detection.
- Failure Boundary.
- Recovery Decision.
- Final Exit Status.

---

## 15. Why Rollback Success Still Means Deployment Failure

Giả sử:

```text
Current Version: A
Requested Version: B
```

Deployment Version B thất bại.

Automatic Rollback khôi phục Version A thành công.

Kết quả:

```text
Requested Deployment: FAILED

Recovery: SUCCESS

Application Availability: RESTORED
```

Deployment Script vẫn cần trả về Exit Code khác 0.

### Incorrect Behavior

```bash
if rollback "$previous_image"; then
    exit 0
fi
```

Cách này khiến Jenkins có thể báo SUCCESS mặc dù Target Version không được triển khai.

### Expected Behavior

```bash
if rollback "$previous_image"; then
    echo "Previous version restored successfully"
fi

exit 1
```

### Result Matrix

| Deployment | Rollback | Overall Result |
|---|---|---|
| Success | Not Required | SUCCESS |
| Failure | Success | FAILURE — Recovered |
| Failure | Failure | FAILURE — Recovery Required |
| Pre-deployment Failure | Not Required | FAILURE — Runtime Unchanged |

Jenkins Build Result và Application Availability là hai khái niệm độc lập.

Một Jenkins Build có thể thất bại trong khi ứng dụng vẫn đang hoạt động bình thường nhờ Automatic Rollback.

---

## 16. Rollback Image Management

### 16.1. Versioned Image References

Lab sử dụng:

```text
homelab-11-8dbc8f0
homelab-12-23bf6e7
homelab-13-397b4bb
```

Versioned Tags giúp xác định các Deployment Candidates.

### 16.2. Local Image Availability

Kiểm tra:

```bash
docker image ls duongbd1997/lacdau-dashboard
```

Kiểm tra Image cụ thể:

```bash
docker image inspect \
    duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

### 16.3. Rollback Without Pull

Deployment Function sử dụng:

```bash
docker compose up -d \
    --no-deps \
    --pull never \
    --wait \
    --wait-timeout 60 \
    dashboard
```

Rollback có thể sử dụng Previous Image đã có trên Local Docker Engine.

Điều này giảm sự phụ thuộc vào:

- Registry Availability.
- Registry Authentication.
- External Network.
- Image Download Time.

### 16.4. Image Retention

Không nên xóa tất cả Previous Images ngay sau khi Deployment thành công.

Các Image cần được giữ lại theo Recovery Policy.

Ví dụ một Retention Policy có thể giữ:

- Current Version.
- Previous Known Good Version.
- Một số phiên bản ổn định gần nhất.

Số lượng cụ thể phụ thuộc vào Storage Capacity và Recovery Requirements.

Lab chưa triển khai Automated Image Retention Policy.

### 16.5. Docker Prune Consideration

Command:

```bash
docker image prune -a
```

có thể xóa các Image không được Container sử dụng, bao gồm Image cần thiết cho Rollback.

Cần xác định Recovery Candidates trước khi thực hiện Cleanup.

Không sử dụng Docker Prune một cách thiếu kiểm soát trên Shared Docker Host.

### 16.6. Tag Immutability

Versioned Tag không tự động đảm bảo Image Content bất biến.

Nếu Tag bị ghi đè, việc triển khai lại cùng Tag có thể sử dụng Image Content khác.

Production Recovery Policy có thể sử dụng:

- Registry-enforced Immutable Tags.
- Image Digest.
- Release Metadata.
- Signed Container Images.

Lab sử dụng Versioned Tags để đơn giản hóa việc học và vận hành.

---

## 17. Failure Injection

### 17.1. Definition

Failure Injection là việc chủ động tạo ra một Failure Scenario có kiểm soát để xác nhận hệ thống có thể phát hiện và xử lý lỗi.

Không thể xác nhận Automatic Rollback chỉ bằng cách chạy Successful Deployment.

Cần kiểm tra Failure Path thực tế.

### 17.2. Objectives

Failure Injection trong Lab nhằm xác nhận:

- Broken Image có thể được tải từ Registry.
- Deployment có thể bắt đầu.
- Runtime Failure được phát hiện.
- Previous Version được khôi phục.
- Recovery được kiểm chứng.
- Persisted Version chính xác.
- Deployment Script trả về Failure Exit Code.

### 17.3. Failure Injection vs Unit Testing

| Unit Testing | Failure Injection |
|---|---|
| Kiểm tra Function hoặc Component | Kiểm tra System Behavior khi xảy ra lỗi |
| Có thể sử dụng Mock | Có thể sử dụng Runtime thật |
| Thường chạy trước Deployment | Có thể kiểm tra Deployment Workflow |
| Xác nhận Logic | Xác nhận Failure Detection và Recovery |

Failure Injection không thay thế Unit Test.

Hai phương pháp kiểm tra các khía cạnh khác nhau của hệ thống.

### 17.4. Safety Boundary

Failure Injection chỉ được thực hiện trong Trusted Homelab.

Không triển khai Broken Image vào Production Environment.

Cần xác định trước:

- Service bị tác động.
- Previous Known Good Version.
- Recovery Mechanism.
- Expected Failure.
- Verification Criteria.
- Cleanup Procedure.

---

## 18. Failure Injection Scenario

### 18.1. Stable Image

```text
duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

### 18.2. Broken Image

```text
duongbd1997/lacdau-dashboard:homelab-0-bad0000
```

Tag được đặt theo quy tắc Deployment Tag Validation:

```text
homelab-<build-number>-<hexadecimal-suffix>
```

Build Number `0` và suffix `bad0000` được sử dụng để nhận diện Failure Injection Image.

Broken Image được chuẩn bị để tạo ra Runtime Healthcheck Failure.

### 18.3. Why Use a Valid Image Tag?

Nếu Image Tag không hợp lệ, Script sẽ dừng tại Input Validation.

Nếu Image không tồn tại, Script sẽ dừng tại Pull Stage.

Hai trường hợp trên không kiểm chứng được Rollback sau khi Runtime Container đã bị thay đổi.

Failure Injection cần đi qua:

```text
Input Validation
    ↓
Previous State Verification
    ↓
Image Pull
    ↓
Container Update
    ↓
Runtime Failure
    ↓
Automatic Rollback
```

### 18.4. Expected Behavior

| Operation | Expected Result |
|---|---|
| Validate Image Tag | Success |
| Verify Previous State | Success |
| Pull Broken Image | Success |
| Update Container | Attempted |
| Healthcheck | Failure |
| Rollback | Success |
| Recovery Smoke Test | Success |
| Persist Previous Version | Success |
| Final Exit Code | Non-zero |

---

## 19. Publishing the Failure Injection Image

### 19.1. Initial Push Failure

Khi thực hiện Docker Push trực tiếp trên Homelab Shell, Command thất bại:

```text
push access denied

insufficient_scope: authorization failed
```

Docker Login trước đó cũng không hoàn thành vì Password hoặc PAT chưa được cung cấp.

### 19.2. Shared Docker Engine vs Docker Authentication

Frontend Agent và Homelab Host sử dụng chung Docker Engine.

Do đó, Image được build trên Homelab có thể được nhìn thấy từ Frontend Agent.

Kiểm tra:

```bash
docker compose exec frontend-agent \
    docker image inspect \
    duongbd1997/lacdau-dashboard:homelab-0-bad0000 \
    --format '{{.Id}}'
```

Kết quả đã xác nhận Frontend Agent có thể truy cập Broken Image.

Tuy nhiên, Docker Image Storage và Docker Client Authentication là hai loại State khác nhau.

| Shared Docker Engine | Docker Client Configuration |
|---|---|
| Container Images | Registry Credentials |
| Containers | Docker Config File |
| Networks | Credential Helpers |
| Volumes | Client Authentication Context |
| Build Cache | Registry Login Session |

Việc sử dụng chung Docker Engine không có nghĩa mọi Docker Client đều có cùng Registry Credentials.

### 19.3. Reuse Jenkins Credentials

Thay vì tạo thêm Docker Hub Login trên Homelab, Lab sử dụng Jenkins Credential đã có:

```text
dockerhub-credentials
```

Failure Injection Job sử dụng Frontend Agent và Credential Binding để Push Broken Image.

Reference Pipeline được lưu trong thư mục:

```text
pipelines/
```

### 19.4. Example Push Stage

```groovy
stage('Push Failure Injection Image') {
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

                docker push \
                    duongbd1997/lacdau-dashboard:homelab-0-bad0000
            '''
        }
    }
}
```

Đây là Pipeline Pattern minh họa việc tái sử dụng Credential đã được cấu hình.

### 19.5. Push Verification

Kết quả thực tế:

```text
homelab-0-bad0000:

digest:
sha256:f6b297f80710b17f9cf1fc89d2b9befe19470fed766bfaafca4a9ede91ea0274

Finished: SUCCESS
```

Broken Image đã được publish thành công lên Docker Hub.

Push thành công chỉ xác nhận Registry chấp nhận Image, không xác nhận Application bên trong Image hoạt động.

---

## 20. Happy Path Verification

Trước khi thực hiện Failure Injection, Deployment Script được kiểm tra lại bằng Stable Image.

```bash
cd ~/workspace/project-2024/shop

./scripts/deploy-dashboard.sh homelab-13-397b4bb

echo "Exit code: $?"
```

Kết quả thực tế:

```text
=== Verify Previous State ===
=== Smoke Test ===

=== Deploy Dashboard ===

Previous image:
duongbd1997/lacdau-dashboard:homelab-13-397b4bb

Target image:
duongbd1997/lacdau-dashboard:homelab-13-397b4bb

=== Pull Image ===

=== Update Container ===

Container lacdau-runtime-dashboard-1 Healthy

=== Smoke Test ===

=== Persist Deployment Version ===

=== Deployment Successful ===

Exit code: 0
```

Container không bị recreate trong lần kiểm tra này vì Image và Configuration không thay đổi.

### Verification Purpose

Happy Path Verification xác nhận việc bổ sung Failure Handling không làm hỏng Successful Deployment Workflow.

Cần kiểm tra cả hai:

```text
Successful Deployment
Failed Deployment with Recovery
```

---

## 21. Execute Failure Injection

Trên Homelab:

```bash
cd ~/workspace/project-2024/shop

./scripts/deploy-dashboard.sh homelab-0-bad0000

echo "Exit code: $?"
```

### Actual Execution Result

```text
=== Verify Previous State ===

=== Smoke Test ===

=== Deploy Dashboard ===

Previous image:
duongbd1997/lacdau-dashboard:homelab-13-397b4bb

Target image:
duongbd1997/lacdau-dashboard:homelab-0-bad0000

=== Pull Image ===

dashboard Pulled

=== Update Container ===

Container lacdau-runtime-dashboard-1 Waiting

container lacdau-runtime-dashboard-1 is unhealthy

=== Deployment Failed ===

=== Rollback Started ===

Restoring image:
duongbd1997/lacdau-dashboard:homelab-13-397b4bb

=== Update Container ===

Container lacdau-runtime-dashboard-1 Healthy

=== Smoke Test ===

=== Persist Deployment Version ===

=== Rollback Successful ===

Previous version restored successfully

Exit code: 1
```

### Observed Behavior

1. Previous State Verification thành công.
2. Broken Image được tải thành công.
3. Docker Compose bắt đầu cập nhật Dashboard.
4. Broken Container không vượt qua Healthcheck.
5. Docker Compose trả về Failure.
6. Deployment Script phát hiện Failure.
7. Automatic Rollback được kích hoạt.
8. Stable Image được triển khai lại.
9. Container đạt trạng thái healthy.
10. Recovery Smoke Test thành công.
11. Persisted Deployment Version được khôi phục.
12. Script trả về Exit Code 1.

Automatic Rollback đã được kiểm chứng bằng Runtime Failure thực tế.

---

## 22. Recovery Verification

Không chỉ dựa vào Log:

```text
=== Rollback Successful ===
```

Cần kiểm tra Actual Runtime State sau Recovery.

### 22.1. Verify Container

```bash
docker compose ps dashboard
```

Kết quả:

```text
NAME:
lacdau-runtime-dashboard-1

IMAGE:
duongbd1997/lacdau-dashboard:homelab-13-397b4bb

STATUS:
Up (healthy)

PORTS:
0.0.0.0:5173->80/tcp
```

### 22.2. Verify Persisted Configuration

```bash
grep '^DASHBOARD_IMAGE=' .env
```

Kết quả:

```text
DASHBOARD_IMAGE=duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

### 22.3. Verify Image and Health

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format 'Image: {{.Config.Image}} | Health: {{.State.Health.Status}}'
```

Kết quả:

```text
Image: duongbd1997/lacdau-dashboard:homelab-13-397b4bb
Health: healthy
```

### 22.4. Verify HTTP Access

```bash
curl -I http://localhost:5173/
```

Kết quả:

```text
HTTP/1.1 200 OK
Server: nginx/1.31.9
Content-Type: text/html
```

### 22.5. Recovery Result

| Verification | Expected | Actual |
|---|---|---|
| Running Image | Stable Image | Passed |
| Persisted Version | Stable Image | Passed |
| Container Health | healthy | Passed |
| HTTP Access | Successful | Passed |
| Deployment Exit Code | Non-zero | 1 |

Recovery thành công trong phạm vi Verification Criteria của Lab.

---

## 23. Recovery Time

### 23.1. Observed Execution Time

Trong Failure Injection Test:

| Operation | Observed Duration |
|---|---|
| Pull Broken Image | 1.3 seconds |
| Wait Until Deployment Failure | 30.9 seconds |
| Restore Previous Container | 15.9 seconds |

Tổng thời gian của hai Container Update Operations được quan sát là khoảng 46.8 giây.

Chưa bao gồm đầy đủ thời gian Previous State Verification, Image Pull, Smoke Test và Persist Operation.

### 23.2. Recovery Timeline

```text
Stable Version Running
        ↓
Deploy Broken Version
        ↓
Healthcheck Failure Detection
        ↓
Automatic Rollback
        ↓
Previous Version Healthy
        ↓
Recovery Smoke Test
        ↓
Application Restored
```

### 23.3. Recovery Time Factors

Recovery Time phụ thuộc vào:

- Image Availability.
- Container Startup Time.
- Healthcheck Interval.
- Healthcheck Retries.
- Healthcheck Start Period.
- Application Initialization.
- Network Availability.
- Smoke Test Retry Policy.
- Runtime Resource Availability.

### 23.4. Recovery Time Objective

Recovery Time Objective (RTO) là mục tiêu thời gian tối đa để khôi phục dịch vụ sau một sự cố.

Lab chưa định nghĩa Formal RTO.

Thời gian quan sát được trong Failure Injection chỉ là kết quả của một lần kiểm thử.

Không thể xem đây là Guaranteed Recovery Time.

### 23.5. Recovery Time vs Downtime

Deployment Duration và Application Downtime không nhất thiết bằng nhau.

Trong Lab, Dashboard sử dụng một Container duy nhất.

Việc thay thế Container có thể gây Downtime trong quá trình Deployment và Rollback.

Chưa có Continuous Availability Monitoring để đo chính xác khoảng thời gian người dùng không thể truy cập ứng dụng.

Automatic Rollback giúp khôi phục dịch vụ nhưng không đồng nghĩa Zero Downtime Deployment.

---

## 24. Jenkins Integration

### 24.1. Existing Deployment Stage

Jenkins gọi Deployment Script thông qua SSH:

```groovy
stage('Deploy to Homelab') {
    when {
        expression {
            params.BUILD_MODE == 'homelab'
        }
    }

    options {
        timeout(time: 5, unit: 'MINUTES')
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

### 24.2. Rollback Location

Automatic Rollback được triển khai trong Deployment Script thay vì Jenkinsfile.

```mermaid
flowchart TD
    A[Jenkins Pipeline]
    A --> B[SSH Remote Command]
    B --> C[Deployment Script]
    C --> D[Deploy Target]
    D --> E{Successful?}
    E -->|Yes| F[Exit 0]
    E -->|No| G[Automatic Rollback]
    G --> H[Exit Non-zero]
    F --> I[Jenkins SUCCESS]
    H --> J[Jenkins FAILURE]
```

### 24.3. Why Rollback Belongs to Deployment Script

Deployment Script có thông tin trực tiếp về:

- Previous Image.
- Target Image.
- Runtime Container.
- Deployment Configuration.
- Health State.
- Recovery Operations.

Jenkins không cần tự xây dựng lại các thông tin này.

### 24.4. Avoid Duplicate Rollback

Không nên đồng thời triển khai hai Rollback Mechanism độc lập:

```text
Deployment Script Automatic Rollback
        +
Jenkins post failure Automatic Rollback
```

Nếu không có cơ chế điều phối, hai Recovery Process có thể xung đột hoặc khôi phục sai phiên bản.

Jenkins `post { failure { ... } }` có thể được sử dụng cho:

- Notification.
- Incident Reporting.
- Diagnostic Log Collection.
- Alerting.

Runtime Recovery được giao cho Deployment Script.

### 24.5. Verification Scope

Failure Injection đã được thực hiện bằng cách gọi Deployment Script trực tiếp trên Homelab.

Đã xác nhận Script trả về Exit Code 1 sau khi Recovery thành công.

SSH Remote Execution và Jenkins Deployment Stage đã được kiểm chứng trước đó.

Tuy nhiên, chưa thực hiện một lần Full Application Jenkins Pipeline cố tình triển khai Broken Image để kiểm chứng toàn bộ Failure Propagation trong cùng một Build.

---

## 25. Deployment Timeout and Interrupted Recovery

### 25.1. Existing Timeout

Jenkins Deployment Stage sử dụng:

```groovy
timeout(time: 5, unit: 'MINUTES')
```

Deployment Script sử dụng:

```bash
--wait-timeout 60
```

Smoke Test sử dụng:

```bash
--retry 10
--retry-delay 2
--max-time 5
```

### 25.2. Timeout Budget

Deployment Timeout cần bao gồm cả Failure Handling.

```text
Connection Time
    +
Previous State Verification
    +
Image Pull
    +
Target Deployment
    +
Target Smoke Test
    +
Rollback Deployment
    +
Recovery Smoke Test
    +
State Persistence
```

Nếu Jenkins Timeout quá ngắn, Recovery có thể bị gián đoạn.

### 25.3. Interrupted Deployment

Automatic Rollback hiện tại chủ yếu xử lý Command Failure trong Execution Flow thông thường.

Các Failure Scenario khác:

- Jenkins Build bị Abort.
- SSH Connection bị ngắt.
- Deployment Process bị kill.
- Docker Engine bị restart.
- Homelab mất điện.

Trong các trường hợp này, Deployment Script có thể không chạy đến Rollback Logic.

### 25.4. Trap

Bash hỗ trợ Signal Handling thông qua `trap`.

Ví dụ:

```bash
trap 'echo "Interrupted" >&2; exit 130' INT
```

Tuy nhiên, thêm `trap` không tự động giải quyết mọi Recovery Scenario.

Nếu thực hiện Rollback từ Signal Handler, cần biết:

- Runtime Mutation đã xảy ra hay chưa.
- Previous Image có hợp lệ hay không.
- Deployment đang ở Phase nào.
- Recovery đã được thực hiện hay chưa.
- Docker Engine còn hoạt động hay không.

`SIGKILL` không thể được xử lý bằng Bash Trap.

Lab chưa triển khai Durable Deployment State hoặc Crash Recovery Mechanism.

---

## 26. Deployment Concurrency and Locking

### 26.1. Race Condition

Giả sử hai Deployment Process chạy đồng thời:

```text
Initial Version: A

Process 1:
Read Previous Version A
Deploy Version B

Process 2:
Read Previous Version A
Deploy Version C
```

Nếu Process 1 thất bại sau khi Process 2 đã triển khai Version C, Process 1 có thể Rollback về Version A.

Kết quả là Version C bị ghi đè ngoài ý muốn.

### 26.2. Jenkins-level Concurrency Control

```groovy
options {
    disableConcurrentBuilds()
}
```

Cấu hình này bảo vệ các Build của cùng một Jenkins Job.

Không bảo vệ Runtime Environment khỏi tất cả Deployment Sources.

### 26.3. Host-level Lock

Có thể sử dụng `flock`:

```bash
exec 9>/tmp/lacdau-dashboard-deploy.lock

flock -n 9 || {
    echo "Another deployment is running" >&2

    exit 1
}
```

Lock cần được giữ trong toàn bộ Critical Section:

```text
Acquire Lock
    ↓
Verify Previous State
    ↓
Capture Previous Image
    ↓
Deploy Target
    ↓
Verify Target
    ↓
Persist Version or Rollback
    ↓
Release Lock
```

Không nên chỉ Lock Container Update Command vì Previous State Verification và Rollback cũng phụ thuộc vào trạng thái nhất quán.

### 26.4. Locking Scope

Host-level Lock chỉ bảo vệ các Process cùng tuân thủ Locking Protocol.

Một người chạy Docker Command trực tiếp vẫn có thể thay đổi Runtime State ngoài Deployment Script.

Distributed Deployment cần cơ chế điều phối phù hợp với nhiều Host hoặc nhiều Controller.

Deployment-level Lock được ghi nhận là hướng mở rộng, chưa phải nội dung đã được kiểm chứng trong Lab.

---

## 27. Failure Scenario Coverage

### 27.1. Test Matrix

| Scenario | Expected Behavior | Verification |
|---|---|---|
| Deploy Stable Image | Success | Tested |
| Redeploy Same Image | Success without unnecessary recreation | Tested |
| Invalid Image Tag | Reject before mutation | Validation implemented |
| Image Pull Failure | Stop before mutation | Not independently tested |
| Previous State Invalid | Reject deployment | Not independently tested |
| Broken Container Healthcheck | Automatic Rollback | Tested |
| Target Smoke Test Failure | Automatic Rollback | Recovery path designed |
| Persist Version Failure | Automatic Rollback | Recovery path designed |
| Rollback Healthcheck Failure | Report recovery failure | Not independently tested |
| Jenkins Abort During Deployment | Recovery may be interrupted | Not implemented |
| Concurrent Deployment | Requires coordination | Not tested |
| First Deployment Without Previous Version | Requires separate policy | Out of scope |

### 27.2. Verification Principle

Một Failure Handling Branch tồn tại trong Source Code không đồng nghĩa Branch đó đã được kiểm chứng.

Cần phân biệt:

```text
Designed
Implemented
Tested
Verified
```

Failure Injection của Lab tập trung vào Healthcheck Failure sau khi Runtime Container đã được cập nhật.

Không mở rộng toàn bộ Failure Scenario vì mục tiêu chính là học Jenkins CI/CD và Automatic Rollback.

---

## 28. Cleanup After Failure Injection

Failure Injection có thể tạo ra các Test Resources:

- Broken Container Images.
- Registry Tags.
- Temporary Build Files.
- Temporary Jenkins Jobs.
- Test Logs.

Các tài nguyên cần được quản lý để không gây nhầm lẫn với Application Release.

### 28.1. Verify Runtime Before Cleanup

```bash
docker compose ps dashboard

grep '^DASHBOARD_IMAGE=' .env
```

Đảm bảo Broken Image không còn được sử dụng trong Runtime Configuration.

### 28.2. Inspect Broken Image

```bash
docker image ls \
    duongbd1997/lacdau-dashboard
```

### 28.3. Remove Local Broken Image

Nếu không còn Container nào cần Image này:

```bash
docker image rm \
    duongbd1997/lacdau-dashboard:homelab-0-bad0000
```

Không cần sử dụng `--force` nếu chưa xác định rõ lý do Image đang được sử dụng.

### 28.4. Registry Cleanup

Local Image Removal không xóa Registry Tag.

Broken Tag có thể được xóa riêng trên Docker Hub nếu không cần giữ lại để tái hiện Failure Injection.

Jenkins Docker Hub PAT hiện tại không cần Delete Permission chỉ để thực hiện CI/CD.

### 28.5. Preserve Learning Artifacts

Nên giữ lại:

- Failure Injection Pipeline Definition.
- Deployment Script.
- Failure Scenario Description.
- Verification Results.
- Technical Notes.

Không cần giữ toàn bộ Broken Image lâu dài nếu có thể tái tạo khi cần.

Việc Cleanup cần được kiểm tra riêng trên Local Docker Engine và Container Registry.

---

## 29. Troubleshooting Rollback

### 29.1. Check Current Container State

```bash
docker compose ps -a
```

### 29.2. Check Container Logs

```bash
docker compose logs --tail 100 dashboard
```

### 29.3. Check Actual Image

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{.Config.Image}}'
```

### 29.4. Check Actual Image ID

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{.Image}}'
```

Image Reference và Image ID cung cấp các thông tin khác nhau.

Image Reference có thể chứa Mutable Tag.

Image ID xác định Image Object mà Container đang sử dụng trong Local Docker Engine.

### 29.5. Check Healthcheck Result

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format '{{json .State.Health}}'
```

### 29.6. Check Persisted Version

```bash
grep '^DASHBOARD_IMAGE=' .env
```

### 29.7. Check Recovery Image Availability

```bash
docker image inspect \
    duongbd1997/lacdau-dashboard:homelab-13-397b4bb
```

### 29.8. Check Application Access

```bash
curl -v http://localhost:5173/
```

### 29.9. Diagnose Failure Phase

| Last Successful Operation | Investigation |
|---|---|
| Previous State Verification | Image Tag hoặc Registry |
| Image Pull | Container Update |
| Container Update | Healthcheck hoặc Smoke Test |
| Smoke Test | State Persistence |
| Rollback Started | Previous Image Availability |
| Rollback Container Update | Recovery Healthcheck |
| Recovery Smoke Test | Persisted State |

Cần xác định Failure Phase trước khi thực hiện Manual Recovery.

---

## 30. Manual Recovery

Automatic Rollback có thể thất bại.

Operator cần có một Recovery Procedure độc lập.

### 30.1. Identify Known Good Image

Ví dụ:

```bash
GOOD_IMAGE="duongbd1997/lacdau-dashboard:homelab-13-397b4bb"
```

Chỉ sử dụng Image đã được xác nhận phù hợp với Runtime Configuration hiện tại.

### 30.2. Ensure Image Availability

```bash
docker image inspect "$GOOD_IMAGE" > /dev/null
```

Nếu Image không tồn tại:

```bash
docker pull "$GOOD_IMAGE"
```

### 30.3. Restore Container

```bash
DASHBOARD_IMAGE="$GOOD_IMAGE" \
    docker compose up -d \
        --no-deps \
        --pull never \
        --wait \
        --wait-timeout 60 \
        dashboard
```

### 30.4. Verify Recovery

```bash
docker compose ps dashboard

curl --fail http://localhost:5173/ \
    > /dev/null
```

Kiểm tra thêm Running Image và Health State:

```bash
docker inspect lacdau-runtime-dashboard-1 \
    --format 'Image: {{.Config.Image}} | Health: {{.State.Health.Status}}'
```

### 30.5. Persist Recovered Version

Chỉ sau khi Recovery được kiểm chứng:

```bash
sed -i \
    "s|^DASHBOARD_IMAGE=.*|DASHBOARD_IMAGE=${GOOD_IMAGE}|" \
    .env
```

Kiểm tra lại:

```bash
grep '^DASHBOARD_IMAGE=' .env
```

### 30.6. Why Manual Recovery May Bypass the Script

Deployment Script có thể yêu cầu Previous State phải healthy trước khi tiếp tục.

Nếu Runtime Environment đang ở trạng thái unhealthy, điều kiện này có thể khiến Script từ chối Deployment.

Manual Recovery cho phép Operator chủ động khôi phục hệ thống sau khi đã xác định Recovery Candidate.

Đây là thao tác vận hành có kiểm soát, không phải lý do để loại bỏ Previous State Verification khỏi Automated Deployment Workflow.

---

## 31. Rollback Limitations

### 31.1. Application Image vs Entire System

Rollback Container Image không đồng nghĩa Rollback toàn bộ hệ thống.

Deployment có thể thay đổi:

- Container Image.
- Database Schema.
- Database Data.
- Environment Configuration.
- Persistent Volumes.
- External API Contracts.
- Message Formats.
- Infrastructure Configuration.

Image Rollback chỉ trực tiếp xử lý Container Image và các Runtime Operations được định nghĩa trong Script.

### 31.2. Database Migration

Ví dụ:

```text
Version A sử dụng column old_name

Version B migration:
    Rename old_name to new_name

Rollback Version A:
    Application expects old_name
    Database contains new_name
```

Version A có thể không còn tương thích với Database Schema sau Migration.

### 31.3. Backward-compatible Migration

Một hướng xử lý là Expand and Contract Pattern:

```text
Expand:
    Add new schema while keeping old schema

Migrate:
    Move or synchronize data

Switch:
    Deploy application using new schema

Contract:
    Remove old schema after compatibility window
```

Mục tiêu là duy trì khả năng tương thích giữa Application Versions trong quá trình chuyển đổi.

### 31.4. Persistent Data

Container Rollback không tự động hoàn tác:

- Database Transactions đã commit.
- Messages đã publish.
- Emails đã gửi.
- Files đã upload.
- External API Requests đã thành công.

Các Side Effects có thể yêu cầu:

- Compensating Actions.
- Data Recovery.
- Backup Restore.
- Idempotency.
- Manual Intervention.

### 31.5. Configuration Compatibility

Previous Image có thể yêu cầu Runtime Configuration khác với Target Image.

Nếu chỉ Rollback Image mà không khôi phục Configuration tương ứng, Previous Version vẫn có thể thất bại.

Production Release Management có thể cần quản lý Image và Configuration như một Release Unit.

### 31.6. Current Lab Scope

Dashboard là Static Frontend Application.

Deployment không thay đổi:

- PostgreSQL Schema.
- PostgreSQL Data.
- Auth Server Image.
- Backend Image.
- Persistent Database Volume.

Vì vậy, Image-based Rollback phù hợp với phạm vi Lab.

Backend Rollback có thể phức tạp hơn và cần được thiết kế riêng.

---

## 32. Rollback in Kubernetes

Các kiến thức trong Lab có thể được chuyển sang Kubernetes và Helm.

### 32.1. Docker Compose vs Kubernetes

| Docker Compose Lab | Kubernetes |
|---|---|
| Container Image Tag | Pod Template Image |
| Previous Image | Previous Deployment Revision |
| Docker Healthcheck | Startup, Readiness, Liveness Probes |
| Compose Update | Deployment Rollout |
| Compose Wait | Rollout Status |
| Bash Rollback | Deployment Undo |
| Persisted Image Reference | Deployment Manifest hoặc Helm Values |
| Deployment Script | CI/CD hoặc Deployment Controller |

Các thành phần trên có trách nhiệm tương tự ở một số khía cạnh nhưng không hoàn toàn tương đương.

### 32.2. Kubernetes Deployment Revision

Kubernetes Deployment có thể tạo ReplicaSet mới khi Pod Template thay đổi.

Ví dụ:

```bash
kubectl set image deployment/dashboard \
    dashboard=repository:version-b
```

Kiểm tra Rollout:

```bash
kubectl rollout status deployment/dashboard \
    --timeout=120s
```

Kiểm tra Revision History:

```bash
kubectl rollout history deployment/dashboard
```

Rollback:

```bash
kubectl rollout undo deployment/dashboard
```

Rollback về Revision cụ thể:

```bash
kubectl rollout undo deployment/dashboard \
    --to-revision=2
```

Khả năng Rollback phụ thuộc vào Revision History còn được lưu giữ.

### 32.3. Kubernetes Does Not Automatically Roll Back

Kubernetes Deployment Controller có thể phát hiện Rollout không đạt Progress Deadline.

Tuy nhiên, nó không mặc định tự động quay về Previous Revision chỉ vì Rollout thất bại.

CI/CD System hoặc một Deployment Controller bổ sung có thể chịu trách nhiệm Recovery.

### 32.4. Example Jenkins Rollout Handling

Ví dụ minh họa:

```bash
kubectl set image deployment/dashboard \
    dashboard="$TARGET_IMAGE"

if kubectl rollout status deployment/dashboard \
    --timeout=120s; then

    echo "Deployment successful"
else
    echo "Deployment failed" >&2

    kubectl rollout undo deployment/dashboard || exit 2

    kubectl rollout status deployment/dashboard \
        --timeout=120s || exit 2

    exit 1
fi
```

Ví dụ này chỉ minh họa Failure Handling cơ bản.

Production Implementation cần xác định đúng Previous Revision, Namespace, Deployment Ownership, Concurrency Policy và Smoke Test.

### 32.5. Kubernetes Readiness

Kubernetes Readiness Probe giúp xác định Pod có sẵn sàng nhận Traffic hay không.

Một Pod chưa ready thường không được đưa vào tập Endpoint sẵn sàng của Service.

Điều này giúp giảm việc chuyển Traffic đến phiên bản chưa hoạt động.

Docker Compose Healthcheck trong Lab chỉ cung cấp Health Signal, không tự động điều phối Traffic tương đương Kubernetes Service.

---

## 33. Helm Rollback

### 33.1. Helm Release

Helm quản lý Kubernetes Resources dưới dạng Release.

Kiểm tra Release History:

```bash
helm history dashboard \
    --namespace lacdau
```

Rollback về Revision cụ thể:

```bash
helm rollback dashboard 2 \
    --namespace lacdau \
    --wait \
    --timeout 5m
```

### 33.2. Helm Automatic Rollback

Với Helm 3, có thể sử dụng:

```bash
helm upgrade --install dashboard ./chart \
    --namespace lacdau \
    --atomic \
    --timeout 5m
```

Đối với Upgrade thất bại, `--atomic` yêu cầu Helm thực hiện Rollback theo cơ chế của Helm.

Với Initial Install thất bại, hành vi của Atomic Install là xóa Installation thất bại thay vì khôi phục một Release trước đó không tồn tại.

Cần kiểm tra phiên bản Helm đang sử dụng vì Flag và Behavior có thể khác giữa các phiên bản lớn.

### 33.3. Helm Rollback Limitations

Helm Rollback không mặc định hoàn tác:

- Database Migration.
- External Side Effects.
- Persistent Volume Data.
- External Infrastructure Changes.
- Mọi thay đổi do Helm Hooks tạo ra.

Helm Release Recovery không đồng nghĩa toàn bộ Application State đã được phục hồi.

### 33.4. Smoke Test After Helm Deployment

Ngay cả khi Helm báo thành công, có thể cần thêm Application-level Smoke Test.

Ví dụ:

```bash
helm upgrade --install dashboard ./chart \
    --wait \
    --timeout 5m

curl --fail "$APPLICATION_URL"
```

Nếu Smoke Test bên ngoài Helm thất bại sau khi Helm Upgrade đã thành công, cơ chế Automatic Rollback của Helm không mặc định biết về Failure đó.

CI/CD Workflow cần xử lý trường hợp này riêng.

---

## 34. Deployment Strategy Comparison

### 34.1. Recreate Deployment

```text
Stop Version A
    ↓
Start Version B
```

Đặc điểm:

- Đơn giản.
- Ít yêu cầu tài nguyên bổ sung.
- Có thể gây Downtime.
- Recovery cần khởi động lại Previous Version.

Docker Compose Workflow của Lab có đặc điểm gần với Recreate Deployment cho một Container.

### 34.2. Rolling Update

```text
A A A
    ↓
A A B
    ↓
A B B
    ↓
B B B
```

Đặc điểm:

- Cập nhật từng phần.
- Có thể duy trì Application Availability.
- Cần Readiness Verification.
- Có thể tồn tại nhiều Application Versions đồng thời.

### 34.3. Blue-Green Deployment

```text
Blue Environment: Version A

Green Environment: Version B
```

Sau khi Version B được kiểm chứng, Traffic được chuyển từ Blue sang Green.

Rollback có thể thực hiện bằng cách chuyển Traffic trở lại Blue Environment nếu môi trường đó vẫn tương thích và hoạt động.

### 34.4. Canary Deployment

```text
Version A: Most Traffic

Version B: Small Portion of Traffic
```

Traffic được chuyển dần sang Version B dựa trên Verification và Monitoring Results.

### 34.5. Comparison

| Strategy | Recovery Mechanism | Resource Requirement | Complexity |
|---|---|---|---|
| Recreate | Restore Previous Version | Low | Low |
| Rolling Update | Restore Previous Revision | Medium | Medium |
| Blue-Green | Switch Traffic Back | High | Medium |
| Canary | Reduce or Remove New Version Traffic | Medium to High | High |

Lab sử dụng Single-container Deployment để tập trung vào Failure Handling và Jenkins Integration.

Không triển khai Blue-Green hoặc Canary Deployment.

---

## 35. Verification Checklist

Các chức năng đã được thực hành và kiểm chứng:

- [x] Refactor Deployment Script thành Reusable Functions.
- [x] Capture Previous Running Image.
- [x] Verify Previous State.
- [x] Preserve Deployment Version.
- [x] Successful Deployment sau khi bổ sung Error Handling.
- [x] Repeated Deployment với cùng Stable Image.
- [x] Prepare Broken Container Image.
- [x] Verify Shared Docker Image Storage.
- [x] Reuse Jenkins Docker Hub Credentials.
- [x] Publish Failure Injection Image.
- [x] Deploy Broken Image.
- [x] Detect Runtime Healthcheck Failure.
- [x] Trigger Automatic Rollback.
- [x] Restore Previous Container Image.
- [x] Verify Recovery Healthcheck.
- [x] Verify Recovery Smoke Test.
- [x] Restore Persisted Deployment Version.
- [x] Return Non-zero Exit Code after Successful Rollback.
- [x] Independently Verify Final Runtime State.

---

## 36. Scope and Limitations

Automatic Rollback trong Lab đã được kiểm chứng đối với Dashboard Runtime Healthcheck Failure.

Các nội dung chưa được triển khai hoặc chưa kiểm chứng đầy đủ:

- Full Jenkins Pipeline Failure Injection.
- First Deployment without Previous Version.
- Rollback Failure Injection.
- Deployment-level Locking.
- Atomic State Persistence.
- Crash Recovery.
- Durable Deployment State.
- Recovery after Host Failure.
- Database Migration Rollback.
- Application Configuration Rollback.
- Automated Image Retention.
- Registry-enforced Immutable Tags.
- Full Business Functionality Smoke Test.
- Continuous Availability Monitoring.
- Formal Recovery Time Objective.
- Zero Downtime Deployment.
- Multi-host Recovery.
- Kubernetes Automatic Rollback.
- Helm-based Deployment Recovery.

Lab không nhằm xây dựng một Production-grade Deployment Platform.

Mục tiêu là hiểu các Failure Handling Concepts và triển khai một Recovery Workflow có thể kiểm chứng trong môi trường thực tế.

---

## 37. Lessons Learned

### Lesson 1 — Build Success Is Not Deployment Success

Một Image có thể được build và publish thành công nhưng không hoạt động tại Runtime.

### Lesson 2 — Running Is Not Healthy

Container Process đang chạy không đảm bảo Application sẵn sàng.

### Lesson 3 — Failure Detection Is Not Recovery

Healthcheck chỉ phát hiện Failure.

Cần một cơ chế riêng để thực hiện Recovery.

### Lesson 4 — Verify Before Persisting

Không cập nhật Deployment Version trước khi Target Application được kiểm chứng.

### Lesson 5 — Preserve a Recovery Candidate

Không xóa Previous Known Good Image ngay sau Deployment.

### Lesson 6 — Recovery Must Be Verified

Rollback cần Healthcheck và Smoke Test giống như Deployment thông thường.

### Lesson 7 — Rollback Success Is Not Deployment Success

Ứng dụng được khôi phục nhưng phiên bản được yêu cầu vẫn triển khai thất bại.

Jenkins cần phản ánh đúng kết quả này.

### Lesson 8 — Failure Handling Requires Explicit Control Flow

Không chỉ dựa vào Bash Strict Mode.

Cần xác định Failure Boundary và xử lý Exit Status rõ ràng.

### Lesson 9 — Test the Failure Path

Không thể xác nhận Automatic Rollback chỉ bằng Successful Deployment.

Failure Injection giúp kiểm chứng Recovery Behavior.

### Lesson 10 — Rollback Is Not a Universal Transaction

Container Image Rollback không tự động hoàn tác Database, Persistent Data hoặc External Side Effects.

---

## 38. Summary

Automatic Rollback là một phần của Deployment Reliability.

Một Deployment Workflow cần xem xét cả Happy Path và Failure Path.

```text
Validate Input
        ↓
Verify Previous State
        ↓
Capture Last Known Good Version
        ↓
Pull Target Image
        ↓
Update Runtime
        ↓
Verify Health
        ↓
Smoke Test
        ↓
Persist Version
```

Nếu xảy ra Failure sau Runtime Mutation:

```text
Detect Failure
        ↓
Restore Previous Image
        ↓
Verify Recovery Health
        ↓
Recovery Smoke Test
        ↓
Restore Persisted Version
        ↓
Report Deployment Failure
```

Kết quả cuối cùng của Lab:

```text
Target Version:
homelab-0-bad0000

Deployment Result:
FAILED

Recovered Version:
homelab-13-397b4bb

Recovery Result:
SUCCESS

Container Health:
healthy

HTTP Response:
200 OK

Deployment Script Exit Code:
1
```

Lab đã hoàn thành một CI/CD Workflow cho Dashboard với các thành phần:

- Jenkins Controller.
- Specialized Frontend Agent.
- Pipeline as Code.
- Source Code Checkout.
- Automated Testing.
- Artifact Management.
- Container Image Build.
- Container Registry.
- SSH Remote Deployment.
- Healthcheck.
- Smoke Test.
- Automatic Rollback.
- Failure Injection.

Các kiến thức này có thể được tái sử dụng khi chuyển sang Kubernetes, Helm hoặc các Deployment Platform khác.

Phần tiếp theo:

`05-runbook.md`

Runbook sẽ tập trung vào các bước dựng lại Jenkins Infrastructure, cấu hình Credentials, tạo Pipeline Jobs, thực hiện Deployment, kiểm tra trạng thái và xử lý các lỗi thường gặp.