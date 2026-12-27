# Chương 1. Tổng quan dự án

## 1.1. Giới thiệu dự án

Lacdau là một hệ thống thương mại điện tử hỗ trợ các chức năng quản lý sản phẩm, đơn hàng và người dùng. Trong phạm vi đồ án, phân hệ quản trị (CMS) được lựa chọn làm đối tượng triển khai trên nền tảng Amazon Web Services (AWS).

Đồ án tập trung vào việc áp dụng các phương pháp và công cụ DevOps nhằm chuẩn hóa, tự động hóa quy trình triển khai và vận hành hệ thống.

## 1.2. Mục tiêu dự án

Mục tiêu của đồ án là xây dựng quy trình triển khai và vận hành hệ thống Lacdau trên AWS, tập trung vào các nội dung sau:

- **Chuẩn hóa môi trường ứng dụng:** Đóng gói các thành phần ứng dụng bằng Docker nhằm chuẩn hóa môi trường thực thi và tăng tính nhất quán giữa các lần triển khai.
- **Quản lý hạ tầng bằng mã nguồn:** Sử dụng Terraform để tự động hóa việc khởi tạo, cấu hình và quản lý vòng đời tài nguyên AWS.
- **Tự động hóa CI/CD:** Xây dựng quy trình kiểm thử, build, publish container image và triển khai ứng dụng bằng Jenkins.
- **Triển khai ứng dụng trên Kubernetes:** Sử dụng Amazon EKS và Helm để quản lý cấu hình, phiên bản và vòng đời ứng dụng.
- **Bảo toàn dữ liệu:** Tách biệt tài nguyên tính toán và lưu trữ, hỗ trợ duy trì dữ liệu và cấu hình Jenkins khi thay thế máy chủ EC2.
- **Kiểm soát quyền truy cập:** Quản lý quyền truy cập tài nguyên AWS và Kubernetes thông qua IAM và RBAC.
- **Kiểm chứng hệ thống:** Đánh giá khả năng tự động hóa, xử lý lỗi, phục hồi sau triển khai thất bại và mức sử dụng tài nguyên.

## 1.3. Phạm vi dự án

### Phạm vi ứng dụng

Đồ án tập trung triển khai các thành phần phục vụ hệ thống quản trị Lacdau:

| Thành phần | Vai trò |
|---|---|
| Dashboard | Cung cấp giao diện quản trị hệ thống. |
| Auth Server | Xử lý xác thực và cấp quyền truy cập. |
| Backend | Xử lý nghiệp vụ và cung cấp API cho Dashboard. |
| PostgreSQL | Lưu trữ dữ liệu của hệ thống. |

### Phạm vi triển khai DevOps

- **Terraform:** Khởi tạo, cấu hình và quản lý vòng đời tài nguyên AWS thuộc phạm vi đồ án.
- **Docker:** Đóng gói ứng dụng và xây dựng môi trường thực thi cho Jenkins.
- **Amazon EC2 và EBS:** Cung cấp tài nguyên tính toán và lưu trữ dữ liệu cho Jenkins.
- **Amazon ECR:** Lưu trữ và quản lý phiên bản container image.
- **Amazon EKS và Helm:** Triển khai, cấu hình và quản lý vòng đời ứng dụng trên Kubernetes.
- **Jenkins:** Tự động hóa quy trình kiểm thử, build, publish container image và triển khai ứng dụng.
- **IAM và RBAC:** Quản lý quyền truy cập tài nguyên AWS và Kubernetes.
- **Ingress, DNS và HTTPS:** Cấu hình định tuyến và truy cập ứng dụng thông qua tên miền.

## 1.4. Lựa chọn công nghệ

### Công nghệ ứng dụng

| Công nghệ | Vai trò |
|---|---|
| Vue.js | Phát triển giao diện Dashboard. |
| Spring Boot | Xây dựng Backend và Auth Server. |
| PostgreSQL | Quản lý và lưu trữ dữ liệu quan hệ. |

### Công nghệ DevOps

| Công nghệ | Cơ sở lựa chọn |
|---|---|
| Amazon Web Services (AWS) | Cung cấp các dịch vụ điện toán, lưu trữ, mạng và quản lý container trong cùng một hệ sinh thái. |
| Terraform | Hỗ trợ quản lý hạ tầng theo mô hình khai báo, quản lý trạng thái tài nguyên và tái tạo hạ tầng từ mã nguồn. |
| Docker | Đóng gói ứng dụng và xây dựng môi trường thực thi cho Jenkins Controller và Build Agent. |
| Amazon EC2 | Cho phép chủ động cấu hình môi trường vận hành Jenkins và các công cụ phục vụ CI/CD. |
| Amazon EBS | Hỗ trợ lưu trữ dữ liệu bền vững, tách biệt vòng đời lưu trữ và tài nguyên tính toán. |
| Amazon ECR | Tích hợp với hệ sinh thái AWS, hỗ trợ quản lý container image và quyền truy cập thông qua IAM. |
| Amazon EKS | Cung cấp nền tảng Kubernetes với Control Plane được AWS quản lý. |
| Helm | Hỗ trợ tái sử dụng cấu hình Kubernetes, quản lý phiên bản release và rollback. |
| Jenkins | Hỗ trợ tùy chỉnh Pipeline, quản lý Build Agent và tích hợp các công cụ trong quy trình CI/CD. |
| Jenkins Configuration as Code (JCasC) | Hỗ trợ lưu trữ và tái sử dụng cấu hình Jenkins dưới dạng YAML, giảm các thao tác cấu hình thủ công khi khởi tạo lại hệ thống. |
| GitHub | Lưu trữ mã nguồn ứng dụng, cấu hình triển khai và mã nguồn hạ tầng, hỗ trợ quản lý phiên bản thông qua Git. |

# Chương 2. Kiến trúc hệ thống

## 2.1. Kiến trúc ứng dụng

Hệ thống quản trị Lacdau được tổ chức thành ba thành phần ứng dụng có thể đóng gói và triển khai độc lập: Dashboard, Auth Server và Backend. Hệ thống sử dụng OAuth2 và JWT để thực hiện xác thực và kiểm soát truy cập tài nguyên.

![[img]](./diagrams/02-01-application-architecture.svg)
*[Hình 2.1. Kiến trúc ứng dụng Lacdau]*

### Kiến trúc xác thực và xử lý nghiệp vụ

- **Dashboard:** Cung cấp giao diện quản trị, đóng vai trò OAuth2 Client và sử dụng Authorization Code Flow kết hợp PKCE để thực hiện xác thực. Access Token được sử dụng khi gửi yêu cầu đến Backend.

- **Auth Server:** Đóng vai trò Authorization Server, hỗ trợ OAuth2 và OpenID Connect, chịu trách nhiệm xác thực người dùng, cấp phát token và cung cấp JWKS Endpoint.

- **Backend:** Đóng vai trò OAuth2 Resource Server, sử dụng Spring Security để xác thực JWT thông qua public key được cung cấp bởi JWKS Endpoint, đồng thời thực hiện kiểm soát quyền truy cập và xử lý nghiệp vụ.

### Kiến trúc dữ liệu

Auth Server và Backend sử dụng chung một PostgreSQL database và schema. Mỗi dịch vụ quản lý và thao tác trên nhóm bảng dữ liệu thuộc phạm vi chức năng của mình.

Mặc dù hai dịch vụ có thể được đóng gói và triển khai độc lập, chúng vẫn sử dụng chung tài nguyên lưu trữ dữ liệu.

## 2.2. Kiến trúc hạ tầng AWS

Hệ thống Lacdau sử dụng hạ tầng Amazon Web Services (AWS) tại Region Singapore (ap-southeast-1). Kiến trúc hạ tầng được tổ chức thành các nhóm chức năng phục vụ quản lý tài nguyên, tự động hóa CI/CD, triển khai ứng dụng và cung cấp khả năng truy cập từ Internet.

![infrastrcuture-Architecture](./diagrams/02-02-aws-infrastructure.svg)
*[Hình 2.2. Kiến trúc hạ tầng AWS của hệ thống Lacdau]*

### Kiến trúc mạng

Hệ thống sử dụng Default VPC có dải địa chỉ CIDR 172.31.0.0/16, bao gồm ba Public Subnet được phân bố trên ba Availability Zone.

| Availability Zone | Subnet CIDR |
|---|---|
| ap-southeast-1a | 172.31.32.0/20 |
| ap-southeast-1b | 172.31.16.0/20 |
| ap-southeast-1c | 172.31.0.0/20 |

Các Subnet sử dụng chung Main Route Table và kết nối Internet thông qua Internet Gateway. Quyền truy cập mạng đến các tài nguyên được kiểm soát thông qua Security Group.

### Hạ tầng quản lý và CI/CD

- **Management EC2:** Cung cấp môi trường quản lý hạ tầng AWS thông qua Terraform, AWS CLI và các công cụ quản lý Kubernetes.
- **Jenkins EC2:** Vận hành Jenkins Controller và các Build Agent dưới dạng Docker container, phục vụ quy trình kiểm thử, đóng gói và triển khai ứng dụng.
- **Amazon EBS:** Cung cấp tài nguyên lưu trữ riêng biệt cho dữ liệu Jenkins, cho phép duy trì dữ liệu khi thay thế máy chủ EC2.
- **Amazon ECR:** Lưu trữ và quản lý các phiên bản container image được tạo ra từ quy trình CI.

Management EC2 và Jenkins EC2 được đặt trong Public Subnet tại Availability Zone ap-southeast-1b.

### Môi trường triển khai ứng dụng

Amazon EKS cung cấp môi trường Kubernetes với Control Plane được AWS quản lý. Managed Node Group được cấu hình sử dụng các EC2 Instance thuộc ba Availability Zone trong VPC.

Các thành phần Dashboard, Auth Server, Backend và PostgreSQL được tổ chức triển khai trong namespace `bdduong-ns`. Helm được sử dụng để quản lý cấu hình và vòng đời của các thành phần ứng dụng.

PostgreSQL sử dụng StatefulSet kết hợp với Persistent Volume Claim để duy trì dữ liệu độc lập với vòng đời của Pod.

### Kiến trúc truy cập ứng dụng

Hệ thống sử dụng Application Load Balancer (ALB) dùng chung, được cấu hình theo mô hình Internet-facing trên ba Public Subnet.

Amazon Route 53 thực hiện phân giải tên miền của từng thành phần ứng dụng đến ALB. Chứng chỉ TLS từ AWS Certificate Manager (ACM) được sử dụng để cung cấp kết nối HTTPS.

Các Ingress Resource được cấu hình sử dụng chung Ingress Group, hỗ trợ định tuyến theo hostname. ALB sử dụng Target Group với Target Type là IP để chuyển tiếp lưu lượng đến các Pod ứng dụng.

| Thành phần | Tên miền |
|---|---|
| Dashboard | bdduong-lacdau-dashboard.do2606.click |
| Auth Server | bdduong-lacdau-auth.do2606.click |
| Backend | bdduong-lacdau-api.do2606.click |

Các yêu cầu HTTP được chuyển hướng sang HTTPS trước khi thực hiện định tuyến đến ứng dụng tương ứng.


## 2.3. Kiến trúc CI/CD

Hệ thống CI/CD của Lacdau được xây dựng trên Jenkins, sử dụng mô hình Controller kết hợp Dynamic Docker Agent. Quy trình Continuous Integration (CI) và Continuous Deployment (CD) được tổ chức thành các Pipeline riêng biệt, hỗ trợ kiểm thử, đóng gói và triển khai độc lập từng thành phần ứng dụng.

![CICD-architecture](./diagrams/02-03-cicd-architecture.svg)
*[Hình 2.3. Kiến trúc CI/CD của hệ thống Lacdau]*

### Tổ chức mã nguồn

Mã nguồn được quản lý trên GitHub và phân chia thành hai Repository theo phạm vi trách nhiệm:

- **Application Repository:** Quản lý mã nguồn, Dockerfile và CI Jenkinsfile riêng của Dashboard, Auth Server và Backend.
- **Infrastructure Repository:** Quản lý cấu hình Jenkins, Agent Image, Job Definition, CD Jenkinsfile dùng chung, Helm Chart, Deployment Script và mã nguồn Terraform.

Các Jenkins Job sử dụng cơ chế Pipeline script from SCM để lấy định nghĩa Pipeline từ Repository tương ứng.

### Kiến trúc thực thi Jenkins

Jenkins Controller được triển khai dưới dạng Docker Container trên Amazon EC2, chịu trách nhiệm điều phối Pipeline, quản lý Job và lưu trữ kết quả thực thi.

Các tác vụ CI/CD được thực hiện trên Dynamic Docker Agent thay vì Built-in Node của Controller. Hệ thống sử dụng ba loại Agent Image được xây dựng phù hợp với từng nhóm công việc:

| Agent | Công cụ chính | Trách nhiệm |
|---|---|---|
| Frontend Agent | Node.js, npm, Docker CLI, AWS CLI | Kiểm thử, build và đóng gói Dashboard |
| Java Agent | JDK, Maven, Docker CLI, AWS CLI | Kiểm thử, build và đóng gói Auth Server, Backend |
| Deployment Agent | Helm, kubectl | Triển khai và kiểm tra ứng dụng trên Kubernetes |

Docker Cloud quản lý việc khởi tạo và thu hồi Agent Container theo nhu cầu thực thi Pipeline. Số lượng Agent Container được giới hạn nhằm kiểm soát mức sử dụng tài nguyên trên máy chủ Jenkins.

Dữ liệu Jenkins được lưu trữ trên Amazon EBS, trong khi Workspace của Agent mang tính tạm thời. Các Docker Named Volume được sử dụng để tái sử dụng npm Cache và Maven Cache giữa các lần thực thi.

### Kiến trúc Continuous Integration

Mỗi thành phần ứng dụng sử dụng một CI Pipeline riêng, thực hiện các công việc kiểm thử, build ứng dụng, lưu trữ Artifact, đóng gói và publish Container Image lên Amazon ECR.

Đối với Auth Server và Backend, môi trường kiểm thử sử dụng PostgreSQL Container được khởi tạo riêng theo từng lần Build. Database được khôi phục từ Seed Data và thu hồi sau khi Pipeline kết thúc.

Container Image của ba ứng dụng được lưu trữ trong cùng một ECR Repository, sử dụng quy ước đặt tên Tag:

`lacdau-{application}-ci-{build_number}-{git_commit}`

Quy ước này hỗ trợ xác định ứng dụng, lần Build và phiên bản mã nguồn tương ứng với từng Container Image.

### Kiến trúc Continuous Deployment

Ba CD Job sử dụng chung một Jenkinsfile và Deployment Script. Ứng dụng cần triển khai được xác định thông qua tên Job, kết hợp với các tham số môi trường và Image Tag.

Hệ thống hỗ trợ ba phương thức thực thi:

- **CI độc lập:** Kiểm thử, build và publish Container Image mà không triển khai ứng dụng.
- **CI kết hợp CD:** Tự động kích hoạt CD sau khi CI thành công và tùy chọn AUTO_DEPLOY được bật.
- **CD độc lập:** Triển khai ứng dụng từ một Container Image đã tồn tại trên ECR mà không cần thực hiện lại CI.

Deployment Agent sử dụng Helm Chart dùng chung và Values File tương ứng với từng ứng dụng để triển khai vào namespace `bdduong-ns` trên Amazon EKS.

Quá trình triển khai sử dụng Helm Upgrade/Install kết hợp tùy chọn Atomic và Wait để hỗ trợ xử lý lỗi triển khai. Kết quả triển khai tiếp tục được kiểm tra thông qua trạng thái Rollout của Kubernetes Deployment.

Quyền truy cập Amazon ECR được quản lý thông qua IAM Role của EC2. Quyền triển khai ứng dụng trên Kubernetes được quản lý thông qua ServiceAccount và RBAC.

## 2.4. Phạm vi quản lý hạ tầng

Kiến trúc hạ tầng của Lacdau được xây dựng trên cơ sở tái sử dụng các tài nguyên AWS có sẵn, kết hợp với việc khởi tạo và quản lý các tài nguyên phục vụ riêng cho đồ án.

Phạm vi quản lý được phân chia theo từng lớp tài nguyên và công cụ thực hiện.

### Hạ tầng AWS có sẵn

Các tài nguyên nền tảng được sử dụng làm cơ sở triển khai hệ thống mà không trực tiếp quản lý vòng đời bằng Terraform của đồ án.

| Nhóm tài nguyên | Thành phần |
|---|---|
| Network | VPC, Public Subnet, Route Table, Internet Gateway |
| Management | Management EC2, EC2 Key Pair |
| Container Platform | EKS Cluster, Managed Node Group |
| Container Registry | ECR Repository |
| Application Access | Shared ALB, ACM Certificate, Route 53 Hosted Zone |

### Hạ tầng quản lý bằng Terraform

Terraform chịu trách nhiệm khởi tạo, cấu hình và quản lý vòng đời các tài nguyên AWS thuộc phạm vi đồ án. Mã nguồn Terraform được tổ chức thành ba nhóm độc lập:

| Nhóm | Tài nguyên quản lý |
|---|---|
| Storage | Persistent EBS Volume phục vụ lưu trữ dữ liệu Jenkins |
| Compute | Jenkins EC2, Security Group, IAM Role, IAM Policy, Instance Profile và EBS Attachment |
| Networking | Route 53 DNS Record phục vụ truy cập các thành phần ứng dụng |

Việc phân chia thành các nhóm độc lập cho phép quản lý vòng đời tài nguyên theo từng phạm vi chức năng, đồng thời hỗ trợ thay thế tài nguyên tính toán mà không cần tái tạo tài nguyên lưu trữ.

### Môi trường vận hành Jenkins

Docker Compose được sử dụng để quản lý môi trường thực thi Jenkins Controller. Jenkins Configuration as Code và Job Definition được sử dụng để lưu trữ và tái sử dụng cấu hình Jenkins.

Các Agent Image được xây dựng từ Dockerfile và được Jenkins khởi tạo theo nhu cầu thực thi Pipeline.

### Tài nguyên Kubernetes

Các tài nguyên ứng dụng được triển khai và quản lý trong namespace `bdduong-ns` thông qua Helm và Kubernetes Manifest, bao gồm:

- Deployment và Service của các thành phần ứng dụng.
- StatefulSet và Persistent Volume Claim của PostgreSQL.
- Ingress Resource phục vụ định tuyến ứng dụng.
- ConfigMap và Secret phục vụ cấu hình ứng dụng.
- ServiceAccount và RBAC phục vụ kiểm soát quyền truy cập Kubernetes.

Cách phân chia này xác định rõ trách nhiệm của từng công cụ trong quá trình triển khai và vận hành, đồng thời tách biệt việc quản lý hạ tầng AWS khỏi việc quản lý môi trường Jenkins và vòng đời ứng dụng trên Kubernetes.

# Chương 3. Hạ tầng AWS và tự động hóa triển khai Jenkins

## 3.1. Thiết kế hạ tầng

Hạ tầng phục vụ CI/CD của Lacdau được thiết kế tập trung vào khả năng tái tạo môi trường, duy trì dữ liệu Jenkins, tự động hóa quá trình khởi tạo máy chủ và kiểm soát tài nguyên thực thi Pipeline.

Các quyết định thiết kế chính bao gồm:

- **Quản lý hạ tầng bằng Infrastructure as Code:** Sử dụng Terraform để khai báo và quản lý các tài nguyên AWS, hỗ trợ tái tạo hạ tầng và kiểm soát thay đổi thông qua mã nguồn.

- **Tách biệt tài nguyên tính toán và lưu trữ:** Jenkins EC2 và Persistent EBS Volume được quản lý theo vòng đời độc lập, cho phép thay thế máy chủ mà vẫn duy trì dữ liệu Jenkins.

- **Tự động hóa quá trình khởi tạo máy chủ:** Sử dụng EC2 User Data kết hợp với Bootstrap Script để chuẩn bị môi trường thực thi, cấu hình lưu trữ và các thành phần cần thiết cho Jenkins.

- **Phân tách môi trường điều phối và thực thi Pipeline:** Jenkins Controller chịu trách nhiệm điều phối, trong khi Dynamic Docker Agent cung cấp môi trường thực thi phù hợp với từng nhóm công việc. Số lượng Agent được giới hạn theo khả năng tài nguyên của máy chủ.

- **Kiểm soát quyền truy cập:** Sử dụng Security Group để giới hạn truy cập mạng và IAM Role để cấp quyền truy cập các dịch vụ AWS cần thiết cho Jenkins.

Các quyết định trên là cơ sở để tổ chức mã nguồn Terraform, thiết kế môi trường vận hành Jenkins và xây dựng quy trình khởi tạo hạ tầng được trình bày trong các mục tiếp theo.

## 3.2. Tổ chức mã nguồn Terraform

Mã nguồn Terraform được tổ chức thành ba Root Module độc lập dựa trên trách nhiệm quản lý và vòng đời của tài nguyên. Mỗi Root Module có cấu hình Provider, Input Variable, Output và Terraform State riêng.
![Terraform RootModule](./diagrams/03-01-terraform-root-modules.svg)
*[Hình 3.1. Tổ chức Terraform Root Module và phạm vi quản lý tài nguyên]*

### Phân chia Root Module

| Root Module | Trách nhiệm | Managed Resources | Data Sources |
|---|---|---:|---:|
| storage | Quản lý EBS Volume lưu trữ dữ liệu Jenkins | 1 | 0 |
| compute | Quản lý Jenkins EC2, IAM, Security Group và EBS Attachment | 9 | 6 |
| networking | Quản lý DNS Record của các thành phần ứng dụng | 3 | 2 |
| **Tổng cộng** | | **13** | **8** |

Root Module `storage` quản lý tài nguyên lưu trữ có vòng đời dài hạn, trong khi `compute` quản lý máy chủ Jenkins và các tài nguyên hỗ trợ có thể được thay thế khi cần thiết.

Root Module `networking` quản lý các DNS Record phục vụ truy cập ứng dụng, độc lập với vòng đời của máy chủ Jenkins.

### Tổ chức cấu hình Terraform

Trong mỗi Root Module, mã nguồn được phân chia thành các file cấu hình theo chức năng:

- **versions.tf và providers.tf:** Khai báo yêu cầu phiên bản và cấu hình Terraform Provider.
- **variables.tf và outputs.tf:** Định nghĩa các tham số đầu vào và giá trị đầu ra.
- **data.tf:** Tham chiếu các tài nguyên AWS đã tồn tại.
- **Resource Configuration:** Khai báo các tài nguyên thuộc phạm vi quản lý của Root Module, được phân chia theo chức năng như Compute, IAM, Security, Storage và DNS.

### Cơ chế tham chiếu tài nguyên

Các tài nguyên AWS có sẵn được truy vấn thông qua Terraform Data Source thay vì được khai báo lại dưới dạng Managed Resource.

Root Module `compute` nhận ID của Persistent EBS Volume thông qua Input Variable `jenkins_data_volume_id`, sau đó truy vấn thông tin Volume bằng Data Source `aws_ebs_volume`.

Cách tiếp cận này cho phép `compute` sử dụng tài nguyên do `storage` quản lý mà không cần truy cập trực tiếp Terraform State của Root Module đó.

Availability Zone của EBS Volume được sử dụng làm điều kiện lựa chọn Subnet cho Jenkins EC2, đảm bảo Subnet được lựa chọn nằm trong cùng Availability Zone với tài nguyên lưu trữ.

Việc gắn EBS Volume vào EC2 được quản lý bởi tài nguyên `aws_volume_attachment` thuộc Root Module `compute`, trong khi vòng đời của EBS Volume vẫn thuộc phạm vi quản lý của `storage`.

### Quản lý Terraform State

Mỗi Terraform Root Module sử dụng Local State độc lập, được lưu trữ trên Management EC2. Cách tổ chức này cho phép quản lý trạng thái và vòng đời của từng nhóm tài nguyên riêng biệt.

Các File Terraform State được sao lưu thủ công về Homelab nhằm giảm nguy cơ mất dữ liệu trạng thái khi Management EC2 gặp sự cố. Quy trình khôi phục từ bản sao lưu chưa được kiểm chứng trong phạm vi đồ án.

### Đánh giá thiết kế

Việc phân chia Root Module giúp giới hạn phạm vi thay đổi hạ tầng trong mỗi lần thực thi Terraform, đồng thời tách biệt tài nguyên lưu trữ dài hạn khỏi tài nguyên tính toán có thể thay thế.

Đổi lại, các Root Module cần được quản lý State riêng biệt và truyền các tham số tham chiếu tài nguyên một cách tường minh. Quá trình khởi tạo hạ tầng cần đảm bảo EBS Volume tồn tại trước khi triển khai Jenkins EC2.

## 3.3. Tài nguyên tính toán và lưu trữ

### Cấu hình tài nguyên tính toán

Jenkins được triển khai trên Amazon EC2 với cấu hình phục vụ việc điều phối và thực thi các CI/CD Pipeline. Các thông số hạ tầng được khai báo thông qua Terraform Input Variable, cho phép điều chỉnh cấu hình máy chủ khi cần thiết.

| Thông số | Cấu hình |
|---|---|
| Instance Type | t3.medium |
| vCPU | 2 |
| RAM | 4 GiB |
| Availability Zone | ap-southeast-1b |
| CPU Credit Mode | Standard |
| Root Volume | 20 GiB, gp3 |
| Persistent Data Volume | 20 GiB, gp3 |
| EBS Encryption | Enabled |
| Instance Metadata Service | IMDSv2 |

EC2 Instance được cấu hình sử dụng CPU Credit Mode Standard nhằm tránh chi phí CPU Credit bổ sung. Instance Metadata Service được cấu hình bắt buộc sử dụng IMDSv2, kết hợp với Metadata Hop Limit bằng 2 để hỗ trợ truy cập thông tin xác thực từ môi trường Container.

### Thiết kế lưu trữ

Hạ tầng Jenkins sử dụng hai EBS Volume với mục đích và vòng đời độc lập.

![ComputeAndStorage](./diagrams/03-02-jenkins-compute-storage.svg)
*[Hình 3.2. Kiến trúc tài nguyên tính toán và lưu trữ Jenkins]*

- **Root Volume:** Lưu trữ hệ điều hành, Docker Engine, Docker Image, Workspace và Build Cache. Volume này thuộc vòng đời của EC2 Instance và được cấu hình tự động xóa khi EC2 bị Terminate.

- **Persistent Data Volume:** Lưu trữ dữ liệu Jenkins Home, bao gồm cấu hình hệ thống, Job Configuration, Credentials, Build History và Artifact được Jenkins lưu trữ. Volume này được quản lý độc lập thông qua Root Module `storage`.

Cả hai Volume đều sử dụng loại gp3 và được bật mã hóa dữ liệu.

Persistent Data Volume được cấu hình cơ chế bảo vệ vòng đời trong Terraform:

```hcl
lifecycle {
  prevent_destroy = true
}
```

Cấu hình này ngăn Terraform thực hiện các thay đổi dẫn đến việc xóa Persistent EBS Volume khi cơ chế bảo vệ vẫn tồn tại trong mã nguồn.

Persistent EBS Volume được gắn vào Jenkins EC2 thông qua tài nguyên `aws_volume_attachment`. Dữ liệu được mount tại `/mnt/jenkins-data` trên máy chủ và thư mục Jenkins Home được ánh xạ vào `/var/jenkins_home` bên trong Jenkins Controller Container thông qua Bind Mount.

### Quản lý vòng đời EC2

EC2 Instance được cấu hình sử dụng User Data để tự động chuẩn bị môi trường vận hành Jenkins. Nội dung User Data được tạo từ Terraform Template, kết hợp với Persistent Volume ID và Git Commit SHA của mã nguồn Bootstrap.

Terraform sử dụng cấu hình sau để thực hiện thay thế EC2 khi nội dung User Data thay đổi:

```hcl
user_data_replace_on_change = true
```

Cơ chế này cho phép tái tạo môi trường vận hành Jenkins trên một EC2 Instance mới khi cấu hình Bootstrap được cập nhật.

![Jenkin replacement](./diagrams/03-03-jenkins-ec2-replacement.svg)
*[Hình 3.3. Vòng đời tài nguyên khi thay thế Jenkins EC2]*

Khi EC2 Instance được thay thế, Root Volume cũ được thu hồi cùng máy chủ, trong khi Persistent EBS Volume được giữ lại và gắn vào EC2 Instance mới.

Môi trường thực thi Jenkins được khởi tạo lại thông qua Bootstrap Script. Jenkins Controller tiếp tục sử dụng dữ liệu Jenkins Home trên Persistent EBS Volume đã tồn tại.

Thiết kế này giúp tách biệt dữ liệu vận hành Jenkins khỏi vòng đời máy chủ, hỗ trợ thay đổi cấu hình tài nguyên tính toán và tái tạo môi trường thực thi mà không cần khởi tạo lại toàn bộ cấu hình Jenkins.

## 3.4. Cấu hình mạng và IAM

Hạ tầng Jenkins được cấu hình nhằm giới hạn phạm vi truy cập quản trị từ bên ngoài, đồng thời cung cấp quyền truy cập các dịch vụ AWS cần thiết cho quá trình thực thi CI/CD Pipeline.

![Jenkins Network Access and IAM](./diagrams/03-04-jenkins-network-iam.svg)

*Hình 3.4. Kiến trúc kiểm soát truy cập mạng và phân quyền AWS của Jenkins.*

### Kiểm soát truy cập mạng

Jenkins EC2 được triển khai trong Public Subnet và sử dụng Security Group riêng để kiểm soát lưu lượng mạng.

| Direction | Protocol | Port | Source/Destination |
|---|---|---|---|
| Inbound | TCP | 22 | Management EC2 — 172.31.31.222/32 |
| Inbound | TCP | 22 | Administrator — CIDR được chỉ định |
| Outbound | All | All | 0.0.0.0/0 |

Security Group chỉ cho phép kết nối SSH từ Management EC2 và địa chỉ mạng của quản trị viên được khai báo thông qua Terraform Input Variable.

Lưu lượng Outbound IPv4 được cho phép để phục vụ việc truy cập GitHub, tải Dependency, Container Image, tương tác với các dịch vụ AWS và kết nối đến Kubernetes API Server trong quá trình thực thi CI/CD Pipeline.

### Kiểm soát truy cập Jenkins Controller

Jenkins Controller không được công khai trực tiếp ra Internet. Ngoài việc giới hạn Inbound Rule tại Security Group, Docker Compose được cấu hình chỉ publish cổng Jenkins trên Loopback Interface của máy chủ:

```yaml
services:
  jenkins:
    ports: !override
      - "127.0.0.1:8080:8080"
```

Quản trị viên sử dụng SSH Local Port Forwarding để truy cập giao diện Jenkins thông qua kết nối SSH đến EC2 Instance.

Dynamic Docker Agent sử dụng Attach Connector để kết nối với Jenkins Controller thông qua Docker Engine. Do đó, hệ thống không cần công khai cổng kết nối dành cho Jenkins Inbound Agent.

### Quản lý quyền truy cập AWS

Quyền truy cập AWS của Jenkins được quản lý thông qua IAM Role gắn với EC2 Instance, thay vì cấu hình AWS Access Key dài hạn trong Jenkins.

Cấu hình IAM bao gồm ba thành phần:

- **IAM Role:** Định nghĩa danh tính AWS của Jenkins EC2. Trust Policy cho phép dịch vụ EC2 đảm nhận Role thông qua `sts:AssumeRole`.
- **IAM Policy:** Khai báo các quyền cần thiết để xác thực, đọc và publish Container Image trên Amazon ECR.
- **Instance Profile:** Liên kết IAM Role với EC2 Instance.

AWS CLI trong CI Agent sử dụng Temporary Credentials được cung cấp thông qua Instance Metadata Service của EC2.

EC2 được cấu hình bắt buộc sử dụng IMDSv2 và Metadata Hop Limit bằng 2 để hỗ trợ truy cập thông tin xác thực từ môi trường Container.

### Phân quyền truy cập Amazon ECR

IAM Policy được thiết kế với phạm vi quyền phục vụ quá trình xác thực, đọc và publish Container Image trên ECR Repository `do2606/bdduong`.

| Nhóm quyền | IAM Action |
|---|---|
| Registry Authentication | ecr:GetAuthorizationToken |
| Layer Verification | ecr:BatchCheckLayerAvailability |
| Layer Upload | ecr:InitiateLayerUpload, ecr:UploadLayerPart, ecr:CompleteLayerUpload |
| Image Publishing | ecr:PutImage |
| Image Retrieval | ecr:BatchGetImage, ecr:GetDownloadUrlForLayer |

Quyền xác thực Registry sử dụng phạm vi Resource là `*` theo yêu cầu của Amazon ECR. Các quyền thao tác với Container Image được giới hạn theo ARN của Repository được sử dụng trong đồ án.

IAM Policy không cấp quyền tạo, xóa ECR Repository hoặc xóa Container Image.

Cách tiếp cận này giúp giới hạn phạm vi quyền truy cập AWS của Jenkins, đồng thời giảm nhu cầu lưu trữ và quản lý AWS Access Key dài hạn trong môi trường CI/CD.


## 3.5. Tự động hóa khởi tạo EC2

Quá trình khởi tạo môi trường Jenkins được tự động hóa thông qua sự kết hợp giữa Terraform, EC2 User Data, Bash Script và systemd. Các thành phần được phân chia trách nhiệm nhằm tách biệt quá trình cấp phát hạ tầng, chuẩn bị môi trường thực thi và quản lý vòng đời Jenkins.

![EC2 Bootstrap Workflow](./diagrams/03-05-ec2-bootstrap-workflow.svg)

*Hình 3.5. Quy trình tự động hóa khởi tạo Jenkins EC2.*

### EC2 User Data và quản lý phiên bản Bootstrap

Terraform sử dụng hàm `templatefile()` để tạo nội dung EC2 User Data từ Template, với hai tham số đầu vào:

- **Git Revision:** Git Commit SHA xác định phiên bản mã nguồn sử dụng trong quá trình Bootstrap.
- **Volume ID:** Định danh Persistent EBS được sử dụng để lưu trữ Jenkins Home.

Khi EC2 được khởi tạo, User Data thực hiện cài đặt Git, tải Infrastructure Repository vào thư mục `/opt/lacdau/source` và checkout mã nguồn tại Git Revision được chỉ định.

Sau đó, User Data gọi Script `bootstrap-jenkins.sh` và truyền Volume ID để bắt đầu quá trình chuẩn bị môi trường Jenkins.

Việc cố định Git Revision giúp kiểm soát phiên bản mã nguồn triển khai, thay vì phụ thuộc vào phiên bản mới nhất của nhánh Git tại thời điểm EC2 được khởi tạo.

### Chuẩn bị môi trường thực thi

Bootstrap Script thực hiện kiểm tra điều kiện môi trường trước khi tiến hành cài đặt và cấu hình các thành phần cần thiết.

| Thành phần | Cấu hình |
|---|---|
| Operating System | Amazon Linux 2023 |
| Architecture | x86_64 |
| Docker Engine | 25.x |
| Docker Compose | v2.24.7 |
| Host User | ec2-user |
| Source Directory | /opt/lacdau/source |
| Runtime Directory | /opt/lacdau/jenkins |

Các bước chuẩn bị môi trường bao gồm:

- **Preflight Checks:** Kiểm tra quyền thực thi, hệ điều hành, kiến trúc CPU, các File cấu hình bắt buộc và trạng thái Jenkins hiện tại.
- **System Utilities:** Kiểm tra sự tồn tại của các công cụ hệ thống cần thiết cho quá trình Bootstrap.
- **Docker Engine:** Cài đặt nếu chưa tồn tại, kiểm tra phiên bản và trạng thái Docker Daemon.
- **Docker Compose:** Cài đặt phiên bản được chỉ định và kiểm tra SHA-256 Checksum của Binary tải về.
- **Docker Permissions:** Cấu hình quyền truy cập Docker cho Host User và xác định Group ID của Docker Socket.

Các Script sử dụng `set -euo pipefail` kết hợp với các điều kiện kiểm tra rõ ràng nhằm dừng quá trình triển khai khi phát hiện lỗi hoặc môi trường không đáp ứng yêu cầu.

### Khởi tạo và bảo vệ Persistent Storage

Persistent EBS được chuẩn bị thông qua Script `setup-jenkins-storage.sh`. Script sử dụng EBS Volume ID để nhận diện NVMe Block Device thay vì phụ thuộc vào tên thiết bị được hệ điều hành cấp phát.

Do quá trình gắn EBS và khởi tạo EC2 có thể diễn ra không đồng thời, Script thực hiện chờ Block Device xuất hiện trong khoảng thời gian tối đa 120 giây trước khi tiếp tục.

Các cơ chế kiểm tra an toàn được áp dụng trước khi thao tác với thiết bị lưu trữ:

| Điều kiện kiểm tra | Mục đích |
|---|---|
| EBS Volume Serial | Xác nhận đúng Volume được chỉ định |
| Root Disk Detection | Ngăn thao tác nhầm ổ đĩa hệ điều hành |
| Block Device Type | Chỉ chấp nhận Whole Disk |
| Partition Detection | Từ chối thiết bị có Partition hoặc thiết bị phụ thuộc |
| Filesystem và Disk Signature | Tránh ghi đè Filesystem hoặc cấu trúc lưu trữ hiện có |

Quá trình xử lý Filesystem được phân chia theo trạng thái của EBS:

- **EBS đã có Filesystem ext4:** Tái sử dụng Filesystem hiện tại mà không thực hiện format.
- **EBS chưa có Filesystem:** Hỗ trợ khởi tạo Filesystem ext4 khi thiết bị không có Disk Signature, chưa được mount và tham số `--initialize` được cung cấp rõ ràng.
- **Filesystem hoặc trạng thái thiết bị không hợp lệ:** Dừng quá trình Bootstrap.

Bootstrap Script hỗ trợ hai chế độ thực thi:

| Chế độ | Tham số | Mục đích |
|---|---|---|
| Tái sử dụng Storage | Volume ID | Chuẩn bị và sử dụng lại EBS đã có Filesystem ext4 |
| Khởi tạo Storage | Volume ID, `--initialize` | Cho phép tạo Filesystem ext4 trên EBS chưa được khởi tạo và đáp ứng các điều kiện an toàn |

Trong lần chuẩn bị Persistent EBS đầu tiên, quản trị viên có thể chủ động thực hiện Bootstrap với tham số `--initialize`:

```bash
sudo bash scripts/bootstrap-jenkins.sh <volume-id> --initialize
```

User Data sử dụng chế độ mặc định, không truyền tham số `--initialize`. Thiết kế này tách biệt thao tác khởi tạo Filesystem lần đầu với quá trình tái tạo môi trường EC2, tránh việc tự động format thiết bị lưu trữ trong quá trình Provisioning.

Sau khi xác định Filesystem hợp lệ, Script cấu hình Persistent Mount thông qua Filesystem UUID trong `/etc/fstab`.

```text
UUID=<filesystem-uuid> /mnt/jenkins-data ext4 defaults,nofail 0 2
```

Script kiểm tra các Mount Point và cấu hình fstab hiện có để tránh ghi đè cấu hình xung đột. Việc sử dụng Filesystem UUID giúp duy trì cấu hình mount mà không phụ thuộc vào tên Block Device.

Thư mục Jenkins Home được tạo nếu chưa tồn tại trên Persistent EBS với Ownership `1000:1000` và Permission `0750`, phù hợp với người dùng Jenkins bên trong Container.

![Jenkins Persistent Storage Validation](./diagrams/03-06-jenkins-storage-validation.svg)

*Hình 3.6. Cơ chế chuẩn bị và kiểm tra Persistent Storage của Jenkins.*

### Chuẩn bị Jenkins Container Image

Sau khi Persistent Storage được chuẩn bị và kiểm tra thành công, Bootstrap Script xây dựng các Container Image cần thiết cho môi trường Jenkins.

| Container Image | Vai trò |
|---|---|
| lacdau-jenkins-controller:local | Jenkins Controller |
| lacdau-jenkins-frontend:local | Frontend Build Agent |
| lacdau-jenkins-java:local | Java Build Agent |
| lacdau-jenkins-deployment:local | Deployment Agent |

Docker Group ID của máy chủ được truyền vào quá trình build Frontend Agent và Java Agent để cấu hình quyền truy cập Docker Socket.

Sau quá trình build, Bootstrap kiểm tra sự tồn tại của toàn bộ Image trước khi tiếp tục cài đặt Runtime Configuration.

Việc chuẩn bị Image trong giai đoạn Bootstrap giúp tách quá trình xây dựng môi trường thực thi khỏi quá trình khởi động Jenkins.

### Cài đặt cấu hình vận hành

Cấu hình vận hành Jenkins được cài đặt tại thư mục `/opt/lacdau/jenkins`, tách biệt với thư mục chứa mã nguồn Infrastructure Repository.

```text
/opt/lacdau/jenkins/
├── .env
├── compose.yaml
├── compose.aws.yaml
└── scripts/
    └── validate-jenkins-storage.sh
```

Các File cấu hình được quản lý bởi người dùng root. File `.env` lưu Docker Group ID của máy chủ và được thiết lập Permission `0600`.

Bootstrap thực hiện kiểm tra cấu hình Docker Compose trước khi tạo systemd Service từ Template. Các tham số Runtime Directory, Validation Script và Filesystem UUID được thay thế bằng giá trị thực tế của môi trường EC2.

Service được kiểm tra bằng `systemd-analyze verify` trước khi cài đặt tại:

```text
/etc/systemd/system/lacdau-jenkins.service
```

### Quản lý vòng đời Jenkins bằng systemd

Jenkins Controller được quản lý thông qua systemd Service, sử dụng Docker Compose để thực hiện các thao tác khởi động và dừng môi trường Jenkins.

| Cấu hình systemd | Vai trò |
|---|---|
| `Requires` và `After` | Khai báo phụ thuộc và thứ tự khởi động đối với Docker Service |
| `RequiresMountsFor` | Yêu cầu các Mount Unit cần thiết cho Persistent Storage |
| `ExecStartPre` | Kiểm tra Persistent Storage trước khi khởi động |
| `ExecStart` | Khởi động Jenkins bằng Docker Compose |
| `ExecStop` | Dừng môi trường Jenkins bằng Docker Compose |
| `Type=oneshot` | Thực thi thao tác khởi động Docker Compose |
| `RemainAfterExit=yes` | Duy trì trạng thái active của Service sau khi lệnh khởi động hoàn thành |

Trước mỗi lần khởi động thông qua systemd Service, Script `validate-jenkins-storage.sh` thực hiện kiểm tra:

- Mount Point đã được mount và Filesystem UUID khớp với giá trị được xác định trong quá trình Bootstrap.
- Filesystem sử dụng ext4 và được mount ở chế độ Read-Write.
- Jenkins Home tồn tại, không phải Symbolic Link và nằm trên Mount Point được chỉ định.
- Ownership của Jenkins Home và quyền truy cập của người dùng Jenkins với UID và GID tương ứng.

Nếu bất kỳ điều kiện kiểm tra nào không hợp lệ, quá trình khởi động Jenkins bị dừng trước khi Docker Compose được thực thi.

Docker Compose đồng thời sử dụng `create_host_path: false` đối với Bind Mount của Jenkins Home để tránh tự động tạo thư mục lưu trữ khi đường dẫn nguồn không tồn tại.

Jenkins được khởi động bằng các Container Image đã được chuẩn bị trước đó:

```bash
docker compose -f compose.yaml -f compose.aws.yaml \
    up -d --no-build --pull never
```

Cấu hình này không thực hiện build hoặc pull Image trong quá trình khởi động Service.

systemd chịu trách nhiệm quản lý vòng đời môi trường Docker Compose, trong khi trạng thái hoạt động của Jenkins Controller bên trong Container được kiểm tra riêng.

### Phạm vi tự động hóa khởi tạo Jenkins

Quá trình Bootstrap tập trung vào việc tự động hóa khởi tạo môi trường hạ tầng và các thành phần cần thiết để vận hành Jenkins, bao gồm Docker Engine, Persistent Storage, Container Image, Runtime Configuration và systemd Service.

Bootstrap kết thúc sau khi hoàn thành việc chuẩn bị môi trường và cài đặt systemd Service, không tự động enable hoặc khởi động Jenkins Controller.

Việc khởi động Service, import, cập nhật hoặc khôi phục cấu hình Jenkins được quản trị viên thực hiện riêng tùy theo trạng thái dữ liệu hiện có.

Phạm vi tự động hóa được giới hạn nhằm giảm độ phức tạp của Bootstrap Script, tránh phải xử lý nhiều trạng thái cấu hình và dữ liệu Jenkins trong quá trình khởi tạo EC2.

Trong trường hợp thay thế EC2 Instance, Persistent EBS chứa Jenkins Home được tái sử dụng, cho phép duy trì cấu hình và dữ liệu Jenkins từ môi trường trước đó mà không cần thực hiện lại toàn bộ quá trình cấu hình Jenkins.

Cách tiếp cận này tách biệt quá trình tái tạo hạ tầng và môi trường thực thi với quá trình quản trị cấu hình Jenkins, đồng thời duy trì khả năng kiểm soát của quản trị viên khi đưa hệ thống vào vận hành.

# Chương 4. Đóng gói ứng dụng và triển khai trên Kubernetes



# Chương 5. Thiết kế và triển khai CI/CD

# Chương 6. Kiểm chứng, đánh giá và kết luận