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

## 4.1. Cấu hình môi trường Amazon EKS

Hệ thống Lacdau được triển khai trên Amazon EKS Cluster do học viện cung cấp. Các tài nguyên Kubernetes của ứng dụng được tổ chức trong Namespace `bdduong-ns`.

| Thành phần | Cấu hình |
|---|---|
| Cluster Name | do2606 |
| AWS Region | ap-southeast-1 |
| Kubernetes Version | 1.36 |
| Namespace | bdduong-ns |
| Default StorageClass | auto-ebs-sc |
| Storage Provisioner | ebs.csi.aws.com |
| Volume Binding Mode | WaitForFirstConsumer |
| Reclaim Policy | Delete |
| IngressClass | alb |

Môi trường EKS được cấu hình với các thành phần hỗ trợ:

- **CoreDNS:** Phân giải DNS nội bộ.
- **AWS EBS CSI Driver:** Cấp phát Persistent Storage cho PostgreSQL.
- **AWS Load Balancer Controller:** Quản lý Application Load Balancer thông qua Ingress Resource.

Dự án sử dụng các thành phần hạ tầng hiện có để triển khai ứng dụng thông qua Helm và Jenkins CI/CD.

<!-- TODO: Bổ sung thông tin Worker Node sau khi hoàn thành kiểm chứng môi trường EKS. -->
## 4.2. Chuẩn bị ứng dụng

Các thành phần ứng dụng Lacdau được cấu hình để hỗ trợ triển khai trong môi trường Container và Kubernetes, tập trung vào việc tách biệt cấu hình môi trường, tái sử dụng Container Image và kiểm tra trạng thái ứng dụng.

### Cấu hình Auth Server và Backend

Auth Server và Backend sử dụng Spring Profile để phân chia cấu hình theo môi trường.

| File cấu hình | Vai trò |
|---|---|
| `application.properties` | Cấu hình chung của ứng dụng |
| `application-DEV.properties` | Cấu hình môi trường phát triển |
| `application-PROD.properties` | Cấu hình môi trường triển khai |

Spring Profile được lựa chọn thông qua Environment Variable `PROFILE_ACTIVE`:

```properties
spring.profiles.active=${PROFILE_ACTIVE:DEV}
```

Trong Profile PROD, các cấu hình phụ thuộc vào môi trường được cung cấp thông qua Environment Variable, bao gồm:

- Thông tin kết nối PostgreSQL.
- OAuth2 Client Configuration, Redirect URI và JWKS Endpoint.
- Cấu hình CORS.
- Cấu hình Email, Cloudinary và các dịch vụ tích hợp.

Ví dụ cấu hình kết nối Database và Auth Server trong Backend:

```properties
spring.datasource.url=${DATASOURCE_URL}
custom.auth.key_set_uri=${AUTH_SERVER_ORIGIN}/oauth2/jwks
custom.client.origins=${DASHBOARD_ORIGIN},${CLIENT_ORIGIN}
```

Phần lớn các giá trị cấu hình dành cho môi trường AWS được quản lý riêng tại thư mục `envs/aws/` trong Infrastructure Repository.

Cách tổ chức này giúp tách biệt mã nguồn ứng dụng với cấu hình triển khai, cho phép thay đổi các thông số môi trường mà không cần chỉnh sửa mã nguồn hoặc build lại Container Image.

Cơ chế quản lý và cung cấp cấu hình cho Kubernetes Workload được trình bày tại mục 4.7.

### Quản lý Database Schema

Trong Profile PROD, cả Auth Server và Backend đều sử dụng cấu hình:

```properties
spring.jpa.hibernate.ddl-auto=validate
```

Hibernate thực hiện kiểm tra sự tương thích giữa Entity Mapping và Database Schema khi ứng dụng khởi động, thay vì tự động tạo hoặc thay đổi cấu trúc Database.

Quá trình chuẩn bị Database Schema và dữ liệu được thực hiện độc lập với quá trình khởi động ứng dụng, được trình bày tại mục 4.6.

### Frontend Runtime Configuration

Dashboard sử dụng Vue.js và Vite để xây dựng các Static Asset, sau đó được đóng gói và phục vụ thông qua Nginx Container.

Để tránh phụ thuộc hoàn toàn vào cấu hình tại Build Time, Dashboard được thiết kế hỗ trợ đọc cấu hình tại Runtime thông qua File `config.js`.

![Frontend Runtime Configuration](./diagrams/04-01-frontend-runtime-configuration.svg)

*Hình 4.1. Cơ chế cấu hình Dashboard tại Runtime.*

File `config.js` được tải trước khi ứng dụng Vue.js được khởi tạo:

```html
<script src="/config.js"></script>
<script type="module" src="/src/main.ts"></script>
```

Các giá trị cấu hình được cung cấp thông qua đối tượng `window.APP_CONFIG`. Ứng dụng ưu tiên sử dụng Runtime Configuration và sử dụng cấu hình Build Time làm giá trị dự phòng.

```typescript
const runtimeConfig = window.APP_CONFIG ?? {}

export const config = {
  resourceUrl:
    runtimeConfig.VITE_RESOURCE_URL ??
    import.meta.env.VITE_RESOURCE_URL,

  authUrl:
    runtimeConfig.VITE_AUTH_URL ??
    import.meta.env.VITE_AUTH_URL,
}
```

Trong quá trình triển khai trên Kubernetes, File cấu hình tương ứng với môi trường được mount vào Dashboard Container tại đường dẫn:

```text
/usr/share/nginx/html/config.js
```

Các nhóm cấu hình được hỗ trợ tại Runtime bao gồm:

- Địa chỉ Backend và Auth Server.
- OAuth2 Client Configuration.
- Callback URI và Logout URI.

Thiết kế này mang lại các lợi ích:

- Tách biệt quá trình build ứng dụng và cấu hình môi trường triển khai.
- Tái sử dụng cùng một Container Image giữa các môi trường.
- Thay đổi cấu hình mà không cần thực hiện lại quá trình build Image.

Do File `config.js` được cung cấp trực tiếp cho trình duyệt, các giá trị trong File không được xem là thông tin bí mật.

### Application Health Check

Auth Server và Backend tích hợp Spring Boot Actuator để cung cấp các Endpoint kiểm tra trạng thái ứng dụng.

```properties
management.endpoints.web.exposure.include=health
management.endpoint.health.probes.enabled=true
management.endpoint.health.show-details=never
```

| Endpoint | Vai trò |
|---|---|
| `/actuator/health` | Kiểm tra trạng thái sức khỏe ứng dụng |
| `/actuator/health/liveness` | Kiểm tra trạng thái sống của ứng dụng |
| `/actuator/health/readiness` | Kiểm tra trạng thái sẵn sàng của ứng dụng |

Các Endpoint này được chuẩn bị để phục vụ Kubernetes Probe và Load Balancer Health Check.

Cấu hình Probe và chiến lược triển khai ứng dụng được trình bày tại mục 4.5.

## 4.3. Thiết kế Container Image

### Chiến lược đóng gói ứng dụng

Mỗi thành phần ứng dụng Lacdau được đóng gói thành một Container Image độc lập.

Quá trình đóng gói được phân chia thành hai giai đoạn:

- **Application Build:** Biên dịch, kiểm thử và tạo Build Artifact trong môi trường Jenkins Agent.
- **Container Packaging:** Sử dụng Dockerfile để đóng gói Build Artifact vào Runtime Image tương ứng.

Dockerfile không trực tiếp thực hiện quá trình biên dịch mã nguồn mà sử dụng Artifact đã được tạo từ CI Pipeline.

![Container Image Build](./diagrams/04-02-container-image-build.svg)

*Hình 4.2. Quy trình đóng gói Container Image.*

| Ứng dụng | Build Tool | Build Artifact | Base Image | Container Port |
|---|---|---|---|---|
| Auth Server | Maven | JAR | eclipse-temurin:17-jre-alpine | 8080 |
| Backend | Maven | JAR | eclipse-temurin:17-jre-alpine | 8080 |
| Dashboard | Vite | dist/ | nginx:alpine | 80 |

Cách tiếp cận này cho phép sử dụng trực tiếp Artifact được tạo từ quá trình Build và kiểm thử, đồng thời không yêu cầu đưa các công cụ biên dịch như Maven hoặc Node.js vào Runtime Image.

### Auth Server và Backend Image

Auth Server và Backend sử dụng Java 17 và được đóng gói dưới dạng Spring Boot Executable JAR.

CI Pipeline thực hiện Build và kiểm thử thông qua Maven Wrapper:

```bash
./mvnw -B clean verify
```

Artifact được tạo trong thư mục `target/` và sử dụng làm đầu vào cho quá trình Docker Build.

Dockerfile của Auth Server:

```dockerfile
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

COPY target/auth-server-0.0.1-SNAPSHOT.jar app.jar

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
```

Backend sử dụng cấu trúc Dockerfile tương tự, với Artifact tương ứng là `backend-0.0.1-SNAPSHOT.jar`.

Cả hai Image sử dụng Eclipse Temurin JRE 17 trên nền Alpine Linux, cung cấp môi trường thực thi Java mà không yêu cầu cài đặt đầy đủ JDK hoặc Maven.

Ứng dụng được khởi chạy từ thư mục `/app` và sử dụng cổng 8080 trong môi trường triển khai.

### Dashboard Image

Dashboard được build thông qua Vite trong CI Pipeline:

```bash
npm run build-only -- --mode runtime
```

Kết quả Build là các Static Asset trong thư mục `dist/`.

Dockerfile sử dụng Nginx làm Runtime Image:

```dockerfile
FROM nginx:alpine

COPY dist/ /usr/share/nginx/html/

COPY nginx.conf /etc/nginx/nginx.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

Nginx phục vụ các Static Asset thông qua cổng 80. Cấu hình Nginx hỗ trợ cơ chế Client-side Routing của Vue.js:

```nginx
location / {
    try_files $uri $uri/ /index.html;
}
```

Dashboard không yêu cầu Node.js trong môi trường Runtime. Các cấu hình phụ thuộc vào môi trường được cung cấp thông qua cơ chế Runtime Configuration đã trình bày tại mục 4.2.

### Quản lý Docker Build Context

Các ứng dụng sử dụng `.dockerignore` để giới hạn những File được đưa vào Docker Build Context.

Thay vì liệt kê từng File cần loại bỏ, dự án áp dụng cách tiếp cận loại bỏ mặc định và chỉ cho phép những File cần thiết cho quá trình đóng gói.

Ví dụ `.dockerignore` của Auth Server:

```dockerignore
**
!Dockerfile
!target/
!target/auth-server-0.0.1-SNAPSHOT.jar
```

Cấu hình tương ứng của Dashboard:

```dockerignore
*
!Dockerfile
!nginx.conf
!dist/
!dist/**
```

| Ứng dụng | Thành phần được đưa vào Build Context |
|---|---|
| Auth Server | Dockerfile và JAR Artifact |
| Backend | Dockerfile và JAR Artifact |
| Dashboard | Dockerfile, nginx.conf và Static Assets |

Cách tổ chức này giúp:

- Giảm lượng dữ liệu được đưa vào Docker Build Context.
- Hạn chế việc đưa các File không cần thiết vào quá trình đóng gói.
- Tách biệt mã nguồn, công cụ Build và tài nguyên Runtime.

Các Container Image sau khi được đóng gói sẽ được gắn Image Tag và lưu trữ trên Amazon ECR. Quy trình quản lý phiên bản và phân phối Image được trình bày tại Chương 5.

## 4.4. Kiến trúc Helm Chart

### 4.4.1. Tổ chức Helm Chart

Hệ thống Lacdau sử dụng hai Helm Chart có sẵn để triển khai các thành phần trên Kubernetes:

- **Web Application Chart:** Sử dụng Helm Chart Template làm nền tảng và thực hiện một số tùy chỉnh để đáp ứng yêu cầu triển khai Auth, Backend và Dashboard.
- **PostgreSQL Chart:** Sử dụng Helm Chart phiên bản 18.12.24 do Bitnami cung cấp.

Cấu trúc thư mục triển khai trên môi trường AWS:

```text
final-project/
├── charts/
│   ├── web-app/
│   └── postgresql/
└── values/
    └── aws/
        ├── auth.yaml
        ├── backend.yaml
        ├── dashboard.yaml
        └── postgres.yaml
```

![Helm Chart Architecture](./diagrams/04-03-helm-chart-architecture.svg)

*Hình 4.3. Tổ chức Helm Chart và cấu hình triển khai.*

### 4.4.2. Tùy chỉnh và tái sử dụng Helm Chart

Auth, Backend và Dashboard sử dụng chung Web Application Chart. Một số tham số được bổ sung vào Chart Template nhằm đáp ứng yêu cầu triển khai của hệ thống:

| Tham số | Mục đích |
|---|---|
| `strategy` | Cấu hình chiến lược cập nhật Deployment. |
| `containerPort` | Cấu hình cổng lắng nghe của ứng dụng. |
| `envFrom` | Nạp biến môi trường từ ConfigMap và Secret. |
| `startupProbe` | Kiểm tra quá trình khởi động ứng dụng. |
| `service.annotations` | Bổ sung Annotation cho Service. |

Cấu hình riêng của từng thành phần được lưu trong các File Values tại thư mục `values/aws/`. Khi triển khai, các giá trị này được sử dụng để ghi đè cấu hình mặc định của Helm Chart.

Cách tổ chức này giúp giảm sự trùng lặp của Kubernetes Manifest và đơn giản hóa việc quản lý cấu hình triển khai.

### 4.4.3. Quản lý Helm Release

Hệ thống được tổ chức thành bốn Helm Release trong Namespace `bdduong-ns`.

| Helm Release | Helm Chart | File Values |
|---|---|---|
| auth | web-app | auth.yaml |
| backend | web-app | backend.yaml |
| dashboard | web-app | dashboard.yaml |
| postgres | postgresql | postgres.yaml |

Mỗi thành phần có thể được cài đặt, cập nhật và quản lý riêng thông qua Helm.

PostgreSQL được quản lý bằng một Release độc lập với các ứng dụng, giúp tách quá trình quản lý cơ sở dữ liệu khỏi quá trình phát hành phiên bản ứng dụng.
## 4.5. Chiến lược triển khai ứng dụng

### Chiến lược cập nhật Deployment

Trong phạm vi đồ án, mỗi ứng dụng được chủ động cấu hình với một Replica và không sử dụng Horizontal Pod Autoscaler nhằm giới hạn mức sử dụng tài nguyên và chi phí vận hành.

| Ứng dụng | Replica | Deployment Strategy |
|---|---:|---|
| Auth Server | 1 | Recreate |
| Backend | 1 | RollingUpdate |
| Dashboard | 1 | RollingUpdate |

Auth Server hiện tại quản lý Session trong bộ nhớ và tạo RSA Key khi khởi động. Việc duy trì đồng thời nhiều Instance có thể gây ra sự không nhất quán trong quá trình xác thực. Vì vậy, Auth Server sử dụng chiến lược Recreate và chấp nhận gián đoạn dịch vụ khi cập nhật.

Backend sử dụng cơ chế xác thực Stateless, trong khi Dashboard sử dụng Nginx để phục vụ nội dung tĩnh. Hai ứng dụng này sử dụng RollingUpdate với cấu hình `maxSurge: 1` và `maxUnavailable: 0` nhằm hạn chế gián đoạn dịch vụ trong quá trình cập nhật.

Backend và Dashboard có đặc điểm thuận lợi cho việc mở rộng theo chiều ngang. Tuy nhiên, hiệu quả mở rộng của toàn hệ thống còn phụ thuộc vào khả năng xử lý của cơ sở dữ liệu và các tài nguyên dùng chung. Việc kiểm thử và đánh giá khả năng mở rộng không nằm trong phạm vi triển khai hiện tại.

### Giới hạn tài nguyên

Resource Requests và Resource Limits được cấu hình cho từng ứng dụng như sau:

| Ứng dụng | CPU Request | CPU Limit | Memory Request | Memory Limit |
|---|---:|---:|---:|---:|
| Auth Server | 100m | 1000m | 512Mi | 1Gi |
| Backend | 100m | 1000m | 512Mi | 1Gi |
| Dashboard | 50m | 500m | 64Mi | 128Mi |

Các thông số trên được lựa chọn nhằm kiểm soát mức sử dụng tài nguyên trong điều kiện năng lực tính toán hạn chế và chi phí vận hành của môi trường triển khai. Các giá trị này chưa được đánh giá hoặc tối ưu hóa thông qua kiểm thử tải.

### Kiểm tra trạng thái ứng dụng

Các ứng dụng sử dụng Kubernetes Health Probe để kiểm tra trạng thái khởi động và hoạt động của Container.

| Probe | Auth Server và Backend | Dashboard |
|---|---|---|
| Startup Probe | /actuator/health/liveness | Không sử dụng |
| Readiness Probe | /actuator/health/readiness | / |
| Liveness Probe | /actuator/health/liveness | / |

Auth Server và Backend sử dụng Health Endpoint của Spring Boot Actuator, trong khi Dashboard sử dụng HTTP Endpoint của Nginx. Các Probe hỗ trợ Kubernetes xác định trạng thái ứng dụng, điều phối lưu lượng và khởi động lại Container khi cần thiết.

## 4.6. PostgreSQL và lưu trữ dữ liệu

### Triển khai PostgreSQL

PostgreSQL được triển khai bằng Bitnami Helm Chart dưới dạng StatefulSet với kiến trúc Standalone. Cơ sở dữ liệu được quản lý bằng Helm Release riêng biệt với các ứng dụng.

PostgreSQL Container Image được cố định bằng Image Digest nhằm duy trì tính nhất quán giữa các lần triển khai.

### Lưu trữ dữ liệu

PostgreSQL sử dụng Persistent Volume Claim để lưu trữ dữ liệu độc lập với vòng đời của Pod.

| Thông số | Cấu hình |
|---|---|
| StorageClass | auto-ebs-sc |
| Access Mode | ReadWriteOnce |
| Storage Capacity | 2Gi |
| Storage Backend | Amazon EBS |

Persistent Volume được cấp phát thông qua StorageClass và EBS CSI Driver của Kubernetes Cluster. Cơ chế này cho phép duy trì dữ liệu khi PostgreSQL Pod được tạo lại, với điều kiện Volume tương ứng vẫn được giữ nguyên.

### Chuẩn bị cơ sở dữ liệu

Ứng dụng Lacdau hiện tại chưa sử dụng cơ chế Database Migration để quản lý Database Schema. Bên cạnh đó, các Test Case của ứng dụng được xây dựng dựa trên bộ dữ liệu có sẵn.

Do đó, đồ án sử dụng Database Dump chứa Schema và dữ liệu ban đầu từ cơ sở dữ liệu hiện có của ứng dụng.

File Dump được lưu trong Infrastructure Repository tại `database/seed/lacdau-seed.dump` và được sử dụng cho hai mục đích:

- Khởi tạo cơ sở dữ liệu trên môi trường triển khai.
- Chuẩn bị cơ sở dữ liệu kiểm thử cho Java CI Pipeline.

Cách tiếp cận này giúp duy trì cấu trúc cơ sở dữ liệu và bộ dữ liệu ban đầu nhất quán giữa các môi trường.

### Quy trình triển khai và khởi tạo dữ liệu

Quá trình triển khai PostgreSQL và khởi tạo dữ liệu được hỗ trợ bởi hai Script:

| Script | Chức năng |
|---|---|
| `deploy-postgres.sh` | Triển khai PostgreSQL bằng Helm. |
| `restore-database.sh` | Khôi phục Schema và dữ liệu ban đầu từ Database Dump. |

Quá trình khôi phục chỉ được thực hiện sau khi PostgreSQL Pod sẵn sàng. Script kiểm tra các bảng hiện có trong Schema `public` và dừng khôi phục nếu phát hiện Schema đã chứa bảng, nhằm hạn chế việc khởi tạo lại cơ sở dữ liệu đang được sử dụng.

Quy trình khởi tạo cơ sở dữ liệu được thực hiện độc lập với CI/CD Pipeline của các ứng dụng.

## 4.7. Quản lý cấu hình và Secret

### Tổ chức cấu hình ứng dụng

Các File cấu hình mẫu được cung cấp trong Infrastructure Repository. Các File chứa giá trị cấu hình thực tế được chuẩn bị và lưu trữ riêng trên Management EC2, nơi thực hiện các thao tác quản lý tài nguyên Kubernetes.

Kubernetes Secret và ConfigMap được sử dụng để cung cấp cấu hình cho các thành phần của hệ thống.

| File cấu hình | Loại tài nguyên | Tên tài nguyên |
|---|---|---|
| db.env | Secret | postgres-secret |
| auth.env | Secret | auth-secret |
| backend.env | Secret | backend-secret |
| dashboard.config.js | ConfigMap | dashboard-config |

### Tự động hóa quản lý cấu hình

Thay vì duy trì các YAML Manifest riêng biệt cho từng Secret và ConfigMap, đồ án sử dụng hai Script để tạo và cập nhật tài nguyên trực tiếp từ các File cấu hình:

- `apply-secrets.sh`: Tạo hoặc cập nhật các Secret từ Env File.
- `apply-configmaps.sh`: Tạo hoặc cập nhật ConfigMap từ File cấu hình của Dashboard.

Cách tiếp cận này giúp giảm số lượng File cần quản lý và đơn giản hóa các thao tác chuẩn bị, cập nhật cấu hình.

Việc quản lý Secret và ConfigMap được thực hiện độc lập với CI/CD Pipeline của ứng dụng, cho phép thay đổi cấu hình mà không cần xây dựng lại Container Image. Các Pod liên quan cần được tạo lại để tiếp nhận cấu hình mới.

## 4.8. Ingress, DNS và HTTPS

### Quản lý Ingress tập trung

Ingress được quản lý độc lập với Helm Release của từng ứng dụng thông qua một Manifest chung tại `networking/aws/ingress.yaml`.

Hệ thống sử dụng AWS Load Balancer Controller để cấu hình các quy tắc định tuyến trên Application Load Balancer dùng chung của Kubernetes Cluster.

Việc tách riêng Ingress giúp quản lý tập trung các quy tắc truy cập từ bên ngoài và duy trì cấu hình định tuyến độc lập với quá trình cập nhật ứng dụng.

### DNS và HTTPS

Hệ thống sử dụng ba Domain riêng biệt tương ứng với ba thành phần của ứng dụng.

| Thành phần | Domain |
|---|---|
| Auth Server | bdduong-lacdau-auth.do2606.click |
| Backend | bdduong-lacdau-api.do2606.click |
| Dashboard | bdduong-lacdau-dashboard.do2606.click |

Các Domain được quản lý bằng Terraform thông qua Route 53 Alias Record và cùng trỏ đến Application Load Balancer có sẵn.

Kết nối HTTPS sử dụng ACM Certificate được cấu hình trên Load Balancer dùng chung. Quá trình xử lý TLS được thực hiện tại Load Balancer.

### Định tuyến và kiểm soát truy cập

Ingress sử dụng Host-based Routing để xác định ứng dụng đích dựa trên Domain của Request.

Các Kubernetes Service của ứng dụng sử dụng loại ClusterIP. Application Load Balancer sử dụng IP Target để chuyển tiếp Request trực tiếp đến các Pod tương ứng.

Đối với Auth Server và Backend, một số đường dẫn nội bộ được hạn chế truy cập từ bên ngoài:

| Đường dẫn | Hành vi |
|---|---|
| `/actuator/**` | Trả về HTTP 404 |
| `/internal/**` | Trả về HTTP 404 |
| Các đường dẫn còn lại | Chuyển tiếp đến ứng dụng |

Các Request đến đường dẫn bị hạn chế được xử lý trực tiếp tại Load Balancer mà không chuyển tiếp đến ứng dụng.

Việc hạn chế truy cập Actuator từ bên ngoài không ảnh hưởng đến cơ chế Health Check của Kubernetes và Load Balancer, do các cơ chế này kiểm tra trực tiếp ứng dụng.

PostgreSQL không được cấu hình Ingress và chỉ được cung cấp thông qua Service nội bộ của Kubernetes Cluster.

# Chương 5. Thiết kế và triển khai CI/CD
# CHƯƠNG 5. THIẾT KẾ VÀ TRIỂN KHAI CI/CD

## 5.1. Chiến lược thiết kế CI/CD

### Phân tách Continuous Integration và Continuous Deployment

Hệ thống CI/CD được thiết kế theo hướng phân tách quá trình Continuous Integration (CI) và Continuous Deployment (CD) thành các Pipeline độc lập.

| Quy trình | Trách nhiệm |
|---|---|
| Continuous Integration | Kiểm tra mã nguồn, thực hiện kiểm thử, xây dựng ứng dụng, đóng gói và phát hành Container Image. |
| Continuous Deployment | Triển khai Container Image được lựa chọn lên Kubernetes và kiểm tra trạng thái triển khai. |

Container Registry đóng vai trò trung gian giữa hai quy trình. Container Image được tạo ra từ CI và được sử dụng trực tiếp trong CD mà không cần xây dựng lại ứng dụng.

Cách tiếp cận này cho phép thực hiện kiểm thử và xây dựng ứng dụng mà không bắt buộc triển khai ngay, đồng thời hỗ trợ triển khai lại các phiên bản Image đã được phát hành trước đó.

### Quản lý vòng đời ứng dụng độc lập

Auth Server, Backend và Dashboard có các Pipeline riêng biệt nhằm hỗ trợ quá trình xây dựng và phát hành độc lập cho từng thành phần.

| Thành phần | CI Job | CD Job |
|---|---|---|
| Auth Server | lacdau-auth-ci | lacdau-auth-cd |
| Backend | lacdau-backend-ci | lacdau-backend-cd |
| Dashboard | lacdau-dashboard-ci | lacdau-dashboard-cd |

Các CI Pipeline được xây dựng phù hợp với công nghệ và yêu cầu kiểm thử của từng ứng dụng.

Ba CD Job sử dụng chung một Pipeline được tham số hóa nhằm tái sử dụng logic triển khai và hạn chế sự trùng lặp trong quá trình bảo trì.

### Chiến lược kích hoạt Pipeline

Mặc dù mã nguồn của các ứng dụng được tổ chức theo mô hình Monorepo, đồ án lựa chọn kích hoạt CI thủ công thay vì tự động kích hoạt theo thay đổi mã nguồn.

Lựa chọn này giúp đơn giản hóa cơ chế kích hoạt Pipeline, hạn chế các lần Build không cần thiết và chủ động kiểm soát thời điểm xây dựng, phát hành phiên bản ứng dụng.

Hệ thống hỗ trợ ba hình thức thực thi:

- Thực thi CI độc lập để kiểm thử, xây dựng và phát hành Container Image.
- Thực thi CD độc lập để triển khai một phiên bản Image đã được phát hành.
- Thực thi CI kết hợp tự động kích hoạt CD sau khi CI hoàn thành thành công.

Chức năng tự động kích hoạt CD được điều khiển thông qua tham số `AUTO_DEPLOY` và được tắt theo mặc định.

Quá trình kiểm thử là điều kiện bắt buộc trước khi phát hành Container Image. Khi kiểm thử thất bại, Pipeline không tiếp tục phát hành Image và không tự động kích hoạt CD.

Khi CD được kích hoạt tự động, CI và CD vẫn duy trì kết quả thực thi độc lập, cho phép phân biệt lỗi trong quá trình xây dựng ứng dụng với lỗi trong quá trình triển khai.

## 5.2. Kiến trúc vận hành Jenkins

### Mô hình vận hành Jenkins

Jenkins được triển khai trên một EC2 Instance riêng biệt bằng Docker Compose, độc lập với Kubernetes Cluster đang vận hành ứng dụng.

Cách tổ chức này giúp tách môi trường xây dựng, kiểm thử và triển khai ứng dụng khỏi môi trường thực thi Application Workload.

Jenkins Controller sử dụng Persistent Storage để duy trì cấu hình và dữ liệu vận hành theo kiến trúc lưu trữ đã trình bày tại Chương 3.

### Phân tách Controller và Agent

Hệ thống sử dụng mô hình Jenkins Controller kết hợp với Dynamic Docker Agent.

Jenkins Controller đảm nhận trách nhiệm quản lý Pipeline, lập lịch thực thi, quản lý Credential và điều phối Agent. Controller được cấu hình với số lượng Executor bằng 0 để không trực tiếp thực thi các công việc Build và Deployment.

Các công việc CI/CD được thực hiện trên các Agent Container được cấp phát theo nhu cầu.

| Agent Template | Trách nhiệm |
|---|---|
| Java | Xây dựng và kiểm thử Auth Server, Backend. |
| Frontend | Xây dựng và kiểm thử Dashboard. |
| Deployment | Triển khai ứng dụng lên Kubernetes. |

Việc phân chia Agent theo nhóm công việc cho phép chuẩn bị môi trường thực thi phù hợp với từng Pipeline mà không cần cài đặt toàn bộ công cụ CI/CD trực tiếp trên Jenkins Controller.

### Cấp phát Dynamic Docker Agent

Jenkins sử dụng Docker Plugin để quản lý việc cấp phát Agent thông qua Docker Cloud.

Khi Pipeline yêu cầu một Agent, Jenkins lựa chọn Agent Template tương ứng và sử dụng Docker Engine trên EC2 để khởi tạo Agent Container.

Do Controller và Agent sử dụng chung Docker Engine, hệ thống sử dụng phương thức Docker Attach để thiết lập kết nối, không cần duy trì các Agent chạy thường trực hoặc cấu hình kết nối SSH riêng cho từng Agent.

Các Agent Container được thu hồi theo Retention Strategy sau khi hoàn thành công việc.

![Jenkins Controller and Dynamic Agent Architecture](./diagrams/05-01-jenkins-dynamic-agent-architecture.svg)

*Hình 5.1. Kiến trúc Jenkins Controller và Dynamic Docker Agent.*

### Kiểm soát thực thi đồng thời

Để phù hợp với tài nguyên hiện tại của Jenkins EC2, hệ thống giới hạn số lượng Dynamic Agent được cấp phát đồng thời.

| Thông số | Cấu hình |
|---|---|
| Controller Executors | 0 |
| Docker Cloud Container Cap | 1 |
| Instance Cap của mỗi Agent Template | 1 |

Cấu hình này cho phép hệ thống duy trì ba loại môi trường thực thi khác nhau nhưng chỉ cấp phát tối đa một Agent thuộc Docker Cloud tại một thời điểm.

Việc giới hạn Agent giúp kiểm soát số lượng công việc CI/CD thực thi đồng thời, thay vì duy trì nhiều Agent Container thường trực trên Jenkins EC2.

## 5.3. Quản lý cấu hình Jenkins

### Chiến lược quản lý cấu hình

Để hạn chế việc lặp lại các thao tác cấu hình Jenkins khi chuyển đổi môi trường triển khai, đồ án sử dụng Jenkins Configuration as Code (JCasC) và Job XML để lưu trữ, điều chỉnh và tái sử dụng các cấu hình đã được thiết lập.

Sau khi Jenkins được đưa vào vận hành, trạng thái hệ thống được duy trì trên Persistent Storage, giúp hạn chế việc phải cấu hình lại Jenkins khi thay thế EC2 Instance.

### Quản lý môi trường Jenkins Controller

Jenkins Controller sử dụng Container Image được xây dựng từ Jenkins phiên bản `2.580.3-jdk21`. Danh sách Plugin cần thiết được quản lý trong file `plugins.txt` và được cài đặt trong quá trình xây dựng Controller Image.

Các nhóm Plugin chính bao gồm:

| Nhóm chức năng | Plugin |
|---|---|
| Pipeline | Workflow Aggregator, Pipeline Model Definition |
| Quản lý mã nguồn | Git |
| Quản lý Credential | Credentials Binding, SSH Credentials |
| Cấp phát Dynamic Agent | Docker Plugin và các Plugin phụ thuộc |
| Báo cáo kiểm thử | JUnit |

Việc quản lý danh sách Plugin cùng Dockerfile giúp chuẩn hóa quá trình chuẩn bị môi trường Controller và giảm các thao tác cài đặt Plugin thủ công.

### Quản lý cấu hình hệ thống

Jenkins Configuration as Code được sử dụng để lưu trữ và tái sử dụng các cấu hình hệ thống, bao gồm:

- Số lượng Executor của Controller.
- Biến môi trường toàn cục.
- Docker Cloud và giới hạn cấp phát Agent.
- Agent Template và các cấu hình thực thi tương ứng.

Cấu hình được tổ chức theo từng môi trường, cho phép điều chỉnh các thông số cần thiết mà không phải thiết lập lại toàn bộ Jenkins thông qua giao diện quản trị.

### Quản lý cấu hình Pipeline Job

Cấu hình của sáu CI/CD Job được xuất và lưu trữ dưới dạng XML trong Infrastructure Repository.

Các file XML lưu trữ thông tin Repository, Branch, đường dẫn Jenkinsfile, Credential ID, tham số thực thi và các thiết lập quản lý Job.

Logic thực thi Pipeline được quản lý riêng trong Jenkinsfile, trong khi Job XML được sử dụng để tái tạo cấu hình Job khi cần thiết.

### Tổ chức các file cấu hình

Các thành phần cấu hình Jenkins chính được tổ chức như sau:

```text
jenkins/
├── controller/
│   ├── Dockerfile
│   └── plugins.txt
├── casc/
│   ├── homelab.yaml
│   ├── aws.yaml
│   └── aws-credentials.yaml
├── jobs/
│   ├── lacdau-auth-ci.xml
│   ├── lacdau-auth-cd.xml
│   ├── lacdau-backend-ci.xml
│   ├── lacdau-backend-cd.xml
│   ├── lacdau-dashboard-ci.xml
│   └── lacdau-dashboard-cd.xml
├── compose.yaml
└── compose.aws.yaml
```

Trong đó, `aws-credentials.yaml` chỉ được sử dụng làm tài liệu tham chiếu để thiết lập Credential thủ công, không chứa thông tin xác thực thực tế.

Quá trình áp dụng JCasC, nhập cấu hình Job và thiết lập Credential được thực hiện chủ động trong giai đoạn thiết lập Jenkins. Sau đó, các cấu hình và dữ liệu vận hành được duy trì trong Jenkins Home trên Persistent Storage.

## 5.4. Tổ chức Repository và Pipeline

### Phân chia Repository

Mã nguồn của đồ án được tổ chức thành hai Repository với trách nhiệm riêng biệt:

| Repository | Nội dung quản lý |
|---|---|
| Application Repository (`project-2024`) | Mã nguồn ứng dụng, mã nguồn kiểm thử, Dockerfile và CI Pipeline. |
| Infrastructure Repository (`VTI-DepOps`) | Terraform, cấu hình Jenkins, Helm Chart, cấu hình triển khai và CD Pipeline. |

Việc phân chia Repository giúp tách biệt quá trình phát triển ứng dụng với quá trình quản lý hạ tầng và triển khai.

### Tổ chức CI Pipeline

Mã nguồn Auth Server, Backend và Dashboard được tổ chức theo mô hình Monorepo. Mỗi ứng dụng có một file `Jenkinsfile.ci` riêng, được quản lý cùng mã nguồn và Dockerfile tương ứng.

Cấu trúc rút gọn của Application Repository:

```text
project-2024/
└── shop/
    ├── auth-server/
    │   ├── Dockerfile
    │   ├── Jenkinsfile.ci
    │   └── pom.xml
    ├── backend/
    │   ├── Dockerfile
    │   ├── Jenkinsfile.ci
    │   └── pom.xml
    ├── dash-board/
    │   ├── Dockerfile
    │   ├── Jenkinsfile.ci
    │   └── package.json
    ├── database/
    │   └── seed/
    │       └── lacdau-seed.dump
    └── docker-compose.test.yaml
```

Cách tổ chức này cho phép quản lý quy trình Build và Test cùng với các thay đổi mã nguồn của từng ứng dụng, đồng thời hỗ trợ tái sử dụng các tài nguyên kiểm thử chung trong Monorepo.

### Tái sử dụng CD Pipeline

Khác với CI Pipeline, quá trình CD không phụ thuộc trực tiếp vào công nghệ xây dựng ứng dụng mà sử dụng Container Image đã được phát hành cùng các cấu hình triển khai Kubernetes.

Do đó, CD Pipeline được quản lý trong Infrastructure Repository cùng với Helm Chart, Values và Deployment Script.

Cấu trúc rút gọn của các thành phần phục vụ triển khai:

```text
VTI-DepOps/
└── final-project/
    ├── charts/
    │   ├── postgresql/
    │   └── web-app/
    ├── jenkins/
    │   └── pipelines/
    │       └── Jenkinsfile.cd
    ├── scripts/
    │   └── deploy-app.sh
    └── values/
        └── aws/
            ├── auth.yaml
            ├── backend.yaml
            ├── dashboard.yaml
            └── postgres.yaml
```

Ba CD Job sử dụng chung file `Jenkinsfile.cd`. Pipeline xác định ứng dụng cần triển khai dựa trên tên Job thông qua biến `JOB_BASE_NAME`.

Người vận hành chỉ cần cung cấp môi trường triển khai và Image Tag tương ứng. Pipeline sử dụng các thông tin này để thực hiện quy trình triển khai chung thông qua Deployment Script.

Cách tiếp cận này giúp duy trì khả năng triển khai độc lập cho từng ứng dụng, đồng thời hạn chế sự trùng lặp trong mã nguồn CD Pipeline.

## 5.5. Môi trường thực thi Agent

### Xây dựng Agent Image theo nhóm công việc

Các Agent Image được xây dựng từ Base Image `jenkins/agent:jdk21` và bổ sung các công cụ phù hợp với từng nhóm công việc.

| Agent | Công cụ chính | Trách nhiệm |
|---|---|---|
| Java | JDK 21, Maven 3.9, Docker CLI, Docker Compose, AWS CLI | Build và kiểm thử Auth Server, Backend; phát hành Container Image. |
| Frontend | Node.js 22, npm, Docker CLI, AWS CLI | Build và kiểm thử Dashboard; phát hành Container Image. |
| Deployment | kubectl v1.37.2, Helm v3.22.1 | Triển khai và kiểm tra trạng thái ứng dụng trên Kubernetes. |

Các công cụ được chuẩn bị trong quá trình xây dựng Agent Image thay vì cài đặt lại trong mỗi lần thực thi Pipeline.

Agent Image được xây dựng trong quá trình Bootstrap Jenkins EC2 và được sử dụng trực tiếp từ Docker Engine trên Host khi Jenkins cấp phát Dynamic Agent.

### Docker-outside-of-Docker

Để thực hiện Container Image Build và khởi tạo môi trường kiểm thử, Java Agent và Frontend Agent sử dụng mô hình Docker-outside-of-Docker (DooD).

Thay vì chạy một Docker Daemon riêng bên trong mỗi Agent, các Agent sử dụng Docker CLI để giao tiếp với Docker Engine trên EC2 thông qua Docker Socket được mount vào Container.

Cách tiếp cận này cho phép tái sử dụng Docker Image và Docker Build Cache trên Host, đồng thời hỗ trợ khởi tạo các Container phục vụ kiểm thử tích hợp.

Các Agent thực thi công việc dưới User `jenkins`. Để User này có thể truy cập Docker Socket, Bootstrap Script xác định Group ID của Docker Socket trên Host và truyền giá trị tương ứng vào quá trình xây dựng Agent Image.

Deployment Agent không được mount Docker Socket vì quá trình triển khai chỉ yêu cầu giao tiếp với Kubernetes API thông qua Helm và kubectl.

### Quản lý Workspace và Dependency Cache

Do Dynamic Agent được thu hồi sau khi hoàn thành công việc, Application Workspace và các dữ liệu Build bên trong Agent cũng được loại bỏ.

Tuy nhiên, việc tải lại toàn bộ Dependency trong mỗi lần Build là không cần thiết. Hệ thống sử dụng Docker Named Volume để duy trì Dependency Cache độc lập với vòng đời Agent.

| Docker Volume | Mount Path | Mục đích |
|---|---|---|
| `lacdau-jenkins-m2-cache` | `/home/jenkins/.m2` | Lưu trữ Maven Dependency và Maven Wrapper Distribution. |
| `lacdau-jenkins-npm-cache` | `/home/jenkins/.npm` | Lưu trữ npm Cache phục vụ quá trình cài đặt Dependency. |

Đối với Java Agent, phạm vi lưu trữ Cache được mở rộng từ thư mục `.m2/repository` sang toàn bộ `.m2` nhằm hỗ trợ Maven Wrapper và khắc phục vấn đề quyền ghi trong quá trình Build.

Các thư mục Cache được khởi tạo với quyền sở hữu phù hợp trong Agent Image để User `jenkins` có thể sử dụng khi Docker Volume mới được tạo.

Application Workspace, thư mục `node_modules` và các Build Output không được chia sẻ giữa các lần thực thi. Pipeline vẫn thực hiện Checkout mã nguồn và xây dựng ứng dụng trong Workspace của Agent hiện tại.

![Agent Execution and Storage Architecture](./diagrams/05-02-agent-execution-storage.svg)

*Hình 5.2. Kiến trúc môi trường thực thi và lưu trữ của Dynamic Agent.*

### Phân chia vòng đời dữ liệu

Các dữ liệu phục vụ quá trình CI/CD được phân chia theo nhu cầu lưu trữ:

| Thành phần | Phạm vi lưu trữ | Vòng đời |
|---|---|---|
| Application Workspace | Agent Container | Theo vòng đời Agent. |
| Maven và npm Cache | Docker Named Volume | Độc lập với vòng đời Agent. |
| Docker Image và Build Cache | Docker Host | Được tái sử dụng giữa các lần Build. |
| Build Artifact và Test Report | Persistent Jenkins Home | Theo chính sách lưu trữ Build của Jenkins. |

Dependency Cache và Docker Build Cache được lưu trữ trên Docker Host, không nằm trên EBS Volume dành riêng cho Jenkins Home. Khi EC2 được thay thế, các Cache này có thể được xây dựng lại trong những lần thực thi tiếp theo.

Cách tổ chức này giúp duy trì môi trường thực thi tạm thời, đồng thời tái sử dụng những dữ liệu cần thiết giữa các lần Build mà không cần duy trì Application Workspace lâu dài.

### Giới hạn của môi trường thực thi

Việc cấp phát Agent Container riêng giúp phân tách môi trường thực thi theo từng nhóm công việc. Tuy nhiên, Java Agent và Frontend Agent có quyền truy cập Docker Socket nên vẫn có khả năng kiểm soát Docker Engine trên Host.

Do đó, mô hình này phù hợp với môi trường Jenkins thực thi các Pipeline đáng tin cậy, nhưng không tạo ra một ranh giới bảo mật độc lập giữa Agent và Docker Host.

## 5.6. Continuous Integration Pipeline

### Quy trình CI tổng thể

Mỗi ứng dụng được xây dựng một CI Pipeline độc lập bằng Jenkins Declarative Pipeline. Các Pipeline sử dụng chung cấu trúc thực thi, trong đó các bước Build và kiểm thử được điều chỉnh phù hợp với công nghệ của từng ứng dụng.

Quy trình CI bao gồm các giai đoạn chính:

- Chuẩn bị cấu hình thực thi và Container Registry.
- Checkout mã nguồn ứng dụng.
- Chuẩn bị môi trường Build và kiểm thử.
- Thực hiện kiểm tra chất lượng mã nguồn và xây dựng ứng dụng.
- Lưu trữ Build Artifact.
- Đóng gói và phát hành Container Image.

Pipeline chủ động làm sạch Workspace trước khi Checkout mã nguồn và không cho phép thực thi đồng thời nhiều Build thuộc cùng một Job.

Quá trình CI không phụ thuộc vào Kubernetes Cluster. Container Image sau khi được phát hành có thể được sử dụng bởi CD Pipeline tại thời điểm triển khai phù hợp.

![Continuous Integration Workflow](./diagrams/05-03-continuous-integration-workflow.svg)

*Hình 5.3. Quy trình Continuous Integration của các ứng dụng.*

### Java CI Pipeline

Auth Server và Backend sử dụng chung mô hình CI dành cho ứng dụng Java và được thực thi trên Java Agent.

Trước khi Build ứng dụng, Pipeline khởi tạo một PostgreSQL Container dành riêng cho kiểm thử và phục hồi dữ liệu từ Seed Database. Môi trường kiểm thử được tạo độc lập cho mỗi lần Build, không sử dụng cơ sở dữ liệu đang phục vụ ứng dụng.

Quá trình Build và kiểm thử được thực hiện thông qua Maven Wrapper:

```bash
./mvnw -B clean verify
```

Maven thực hiện các giai đoạn trong Build Lifecycle đến phase `verify`, bao gồm biên dịch mã nguồn, thực thi các kiểm thử được cấu hình và đóng gói ứng dụng.

JAR Artifact được tạo ra từ quá trình này được sử dụng trực tiếp để xây dựng Container Image, không thực hiện lại quá trình Build ứng dụng trong Dockerfile.

Chi tiết về môi trường cơ sở dữ liệu phục vụ kiểm thử được trình bày tại mục 5.7.

### Frontend CI Pipeline

Dashboard Pipeline được thực thi trên Frontend Agent với các bước kiểm tra và xây dựng ứng dụng được phân tách rõ ràng.

| Stage | Nội dung thực hiện |
|---|---|
| Install Dependencies | Cài đặt Dependency dựa trên Lockfile bằng `npm ci`. |
| Generate Types | Khởi tạo các Type Declaration được sinh tự động bởi Vite Plugin. |
| Type Check | Kiểm tra kiểu dữ liệu bằng `vue-tsc`. |
| Unit Test | Thực thi kiểm thử bằng Vitest và xuất JUnit Report. |
| Build Application | Xây dựng Frontend Artifact bằng Vite với chế độ `runtime`. |

Dashboard sử dụng các Plugin hỗ trợ tự động Import và sinh Type Declaration. Các file Type Declaration được sinh tự động không được lưu trữ trong Git, do đó cần được tạo lại khi Pipeline thực thi trong Workspace mới.

Để giải quyết vấn đề này, script `generate-types.mjs` được bổ sung nhằm khởi tạo Vite Server ở chế độ Middleware, kích hoạt cơ chế sinh Type Declaration của các Plugin và đóng Server sau khi khởi tạo.

Việc tách riêng bước Generate Types cho phép Pipeline thực hiện Type Check và Unit Test trước khi xây dựng Frontend Artifact.

Frontend Artifact được xây dựng với chế độ `runtime` để hỗ trợ cơ chế cấu hình ứng dụng tại thời điểm triển khai đã trình bày tại mục 4.2.

### Kiểm soát chất lượng trước khi phát hành Image

Các bước Build và kiểm thử đóng vai trò là Quality Gate trong CI Pipeline.

Container Image chỉ được xây dựng và phát hành sau khi các bước kiểm tra bắt buộc của ứng dụng hoàn thành thành công.

Ngoài cơ chế dừng Pipeline khi một Stage thất bại, cấu hình `skipStagesAfterUnstable()` được sử dụng để ngăn thực thi các Stage tiếp theo khi Build có trạng thái Unstable.

JUnit Report được thu thập trong phần `post` của Stage kiểm thử với điều kiện `always`. Cơ chế này cho phép Jenkins ghi nhận kết quả kiểm thử ngay cả khi quá trình thực thi kiểm thử thất bại, với điều kiện file báo cáo đã được tạo.

Phạm vi kiểm soát chất lượng hiện tại tập trung vào khả năng Build, kiểm tra kiểu dữ liệu đối với Frontend và các kiểm thử tự động của ứng dụng.

### Quản lý kết quả Build

Sau khi hoàn thành quá trình Build và kiểm thử, các Application Artifact được lưu trữ trên Jenkins trước khi đóng gói Container Image.

| Ứng dụng | Build Artifact |
|---|---|
| Auth Server | `auth-server-0.0.1-SNAPSHOT.jar` |
| Backend | `backend-0.0.1-SNAPSHOT.jar` |
| Dashboard | Nội dung thư mục `dist/` |

Jenkins Artifact Fingerprinting được sử dụng để hỗ trợ nhận diện và truy xuất các Artifact được tạo ra trong quá trình Build.

JUnit Report, Build History và các Artifact được lưu trữ trong Jenkins Home, cho phép truy cập lại kết quả Build sau khi Dynamic Agent đã được thu hồi.

Để kiểm soát dung lượng lưu trữ, các CI Job được cấu hình chính sách giữ lại tối đa 20 Build và Artifact của 10 Build gần nhất.

Container Image là đầu ra cuối cùng của CI Pipeline và được phát hành lên Container Registry để phục vụ quá trình triển khai ứng dụng.

## 5.7. Kiểm thử tích hợp trong môi trường độc lập

### Thiết kế môi trường kiểm thử

Các kiểm thử tích hợp của Auth Server và Backend yêu cầu PostgreSQL cùng với Database Schema và dữ liệu nghiệp vụ có sẵn.

Thay vì sử dụng cơ sở dữ liệu đang vận hành hoặc duy trì một Test Database dùng chung, mỗi Java CI Build tự khởi tạo một môi trường PostgreSQL riêng và thu hồi môi trường này sau khi hoàn thành.

Cách tiếp cận này giúp quá trình kiểm thử không phụ thuộc vào trạng thái của hệ thống đang vận hành, đồng thời hạn chế ảnh hưởng của dữ liệu được tạo ra từ những lần kiểm thử trước.

### Cấp phát môi trường theo từng Build

Môi trường kiểm thử được định nghĩa trong file `shop/docker-compose.test.yaml` và được khởi tạo trực tiếp từ Java Agent thông qua Docker Engine trên Jenkins EC2.

| Thành phần | Cấu hình |
|---|---|
| Container Image | `postgres:17-alpine` |
| Service Name | `db` |
| Database | `lacdau_test` |
| Data Storage | tmpfs |
| Health Check | `pg_isready` |
| Published Port | Không |

Mỗi lần thực thi Pipeline sử dụng một Docker Compose Project Name được xác định theo ứng dụng và Build Number:

```text
lacdau-{application}-ci-{build_number}
```

Docker Compose sử dụng Project Name để tạo và quản lý các tài nguyên tương ứng, bao gồm PostgreSQL Container và Docker Network.

Pipeline chờ PostgreSQL đạt trạng thái Healthy trước khi tiếp tục quá trình chuẩn bị dữ liệu kiểm thử.

### Kết nối Agent với Test Database

Sau khi PostgreSQL Container được khởi tạo, Java Agent được kết nối vào Docker Network của môi trường kiểm thử.

Ứng dụng sử dụng Docker DNS để truy cập PostgreSQL thông qua Service Name `db` thay vì sử dụng địa chỉ IP cố định hoặc công khai Database Port trên Host.

Thông tin kết nối được truyền từ Jenkins Pipeline vào Test Profile thông qua các biến môi trường:

| Biến môi trường | Mục đích |
|---|---|
| `TEST_DATASOURCE_URL` | Địa chỉ kết nối Test Database. |
| `TEST_DATASOURCE_USERNAME` | Tài khoản cơ sở dữ liệu kiểm thử. |
| `TEST_DATASOURCE_PASSWORD` | Mật khẩu cơ sở dữ liệu kiểm thử. |

Địa chỉ kết nối trong môi trường CI:

```text
jdbc:postgresql://db:5432/lacdau_test
```

Cách tổ chức này cho phép sử dụng cùng cấu hình kiểm thử của ứng dụng mà không cần thay đổi mã nguồn khi thực thi trên Jenkins.

![Isolated Integration Testing Environment](./diagrams/05-04-integration-testing-environment.svg)

*Hình 5.4. Kiến trúc môi trường kiểm thử tích hợp của Java CI Pipeline.*

### Chuẩn bị dữ liệu kiểm thử

Để đảm bảo các lần kiểm thử bắt đầu từ một tập dữ liệu xác định, Seed Database được lưu trữ cùng Application Repository tại:

```text
shop/database/seed/lacdau-seed.dump
```

Sau khi PostgreSQL sẵn sàng, Pipeline sử dụng `pg_restore` để phục hồi Database Schema và dữ liệu vào Test Database.

Auth Server và Backend sử dụng Test Profile với cấu hình Hibernate `ddl-auto=validate` nhằm kiểm tra tính tương thích giữa Entity Mapping và Database Schema đã được phục hồi, thay vì tự động tạo hoặc cập nhật Schema trong quá trình kiểm thử.

Sau khi hoàn thành bước chuẩn bị dữ liệu, Pipeline thực hiện Maven Verify và thu thập kết quả kiểm thử.

### Quản lý vòng đời môi trường kiểm thử

Dữ liệu PostgreSQL được lưu trữ trên tmpfs thay vì sử dụng Persistent Volume, do dữ liệu kiểm thử chỉ cần tồn tại trong phạm vi một lần Build.

Các thao tác thu hồi tài nguyên được thực hiện trong phần `post` của Pipeline với điều kiện `always`, bao gồm:

- Ngắt kết nối Java Agent khỏi Docker Network của môi trường kiểm thử.
- Dừng và xóa PostgreSQL Container.
- Xóa Docker Network thuộc Compose Project.

Quá trình thu hồi được thực hiện cả khi Pipeline thành công hoặc thất bại, với điều kiện môi trường thực thi vẫn có khả năng thực hiện các Post Action.

Sau khi hoàn thành Pipeline, Jenkins chỉ cần duy trì Build Artifact, Test Report và các Cache phục vụ những lần Build tiếp theo.

Cách tổ chức này giúp tự động hóa toàn bộ vòng đời môi trường kiểm thử, từ cấp phát tài nguyên, chuẩn bị dữ liệu, thực thi kiểm thử đến thu hồi tài nguyên mà không yêu cầu chuẩn bị Test Database thủ công trước mỗi lần Build.

## 5.8. Container Registry và quản lý phiên bản Image

### Tổ chức Container Registry

Amazon Elastic Container Registry (ECR) được sử dụng làm nơi lưu trữ và phân phối Container Image giữa CI Pipeline và môi trường triển khai trên Kubernetes.

Ba ứng dụng Auth Server, Backend và Dashboard sử dụng chung ECR Repository được cấp cho dự án.

| Thành phần | Giá trị |
|---|---|
| Container Registry | Amazon ECR |
| AWS Region | `ap-southeast-1` |
| Repository | `do2606/bdduong` |

Các Container Image được phân biệt thông qua quy ước Image Tag thay vì sử dụng Repository riêng cho từng ứng dụng.

### Quy ước định danh phiên bản Image

Mỗi Container Image được định danh dựa trên tên dự án, ứng dụng, Jenkins Build Number và Git Commit tương ứng.

```text
lacdau-{application}-ci-{build_number}-{git_commit}
```

Trong đó:

| Thành phần | Ý nghĩa |
|---|---|
| `lacdau` | Định danh dự án. |
| `application` | Ứng dụng được xây dựng. |
| `ci` | Image được tạo từ CI Pipeline. |
| `build_number` | Số thứ tự Build của Jenkins Job. |
| `git_commit` | Git Commit Hash dạng rút gọn của mã nguồn được Build. |

Ví dụ các Image Tag được phát hành trong quá trình kiểm chứng trên AWS:

| Ứng dụng | Image Tag |
|---|---|
| Auth Server | `lacdau-auth-ci-1-d546d5b` |
| Backend | `lacdau-backend-ci-1-d546d5b` |
| Dashboard | `lacdau-dashboard-ci-1-d546d5b` |

Quy ước này hỗ trợ phân biệt các Container Image trong cùng Repository, đồng thời cho phép truy xuất Jenkins Build và phiên bản mã nguồn tương ứng.

### Quản lý phiên bản triển khai

CD Pipeline tiếp nhận Image Tag dưới dạng tham số đầu vào và sử dụng phiên bản Container Image đã được phát hành bởi CI Pipeline.

Image Tag được truyền vào Helm thông qua cấu hình `image.tag`, cho phép lựa chọn phiên bản triển khai mà không cần thay đổi Helm Chart hoặc xây dựng lại ứng dụng.

Việc sử dụng Image Tag cụ thể thay vì `latest` giúp xác định phiên bản ứng dụng được triển khai, đồng thời hỗ trợ triển khai lại các phiên bản trước đó nếu Container Image tương ứng vẫn còn tồn tại trong Registry.

Cách tổ chức này duy trì sự độc lập giữa quá trình xây dựng và quá trình triển khai ứng dụng. Một phiên bản Image có thể được phát hành thành công mà không bắt buộc phải triển khai ngay lập tức.

## 5.9. Continuous Deployment Pipeline

### Quy trình triển khai dùng chung

Ba CD Job sử dụng chung một Jenkinsfile và được thực thi trên Dynamic Deployment Agent.

Quy trình CD được tổ chức thành ba Stage chính:

| Stage | Trách nhiệm |
|---|---|
| Checkout | Làm sạch Workspace và lấy cấu hình triển khai từ Infrastructure Repository. |
| Prepare Deployment | Xác định ứng dụng, kiểm tra tham số và lựa chọn Kubernetes Credential. |
| Deploy Application | Cung cấp Credential và thực thi Deployment Script. |

CD Pipeline không thực hiện lại quá trình Build ứng dụng mà sử dụng Container Image đã được phát hành bởi CI Pipeline.

### Xác định và kiểm tra tham số triển khai

Ứng dụng cần triển khai được xác định thông qua Jenkins Job Name. Mỗi CD Job được ánh xạ tới một ứng dụng tương ứng, thay vì yêu cầu người vận hành lựa chọn tên ứng dụng trong mỗi lần triển khai.

Pipeline tiếp nhận hai tham số:

| Tham số | Mục đích |
|---|---|
| `ENVIRONMENT` | Xác định môi trường triển khai. |
| `IMAGE_TAG` | Xác định phiên bản Container Image cần triển khai. |

Trước khi thực hiện triển khai, Pipeline kiểm tra các điều kiện sau:

- Môi trường triển khai hợp lệ và phù hợp với cấu hình của Jenkins.
- Jenkins Job được ánh xạ tới một ứng dụng được hỗ trợ.
- Image Tag có định dạng hợp lệ.
- Image Tag trên AWS có tiền tố tương ứng với ứng dụng cần triển khai.
- Kubernetes Credential được lựa chọn theo môi trường triển khai.

Việc kiểm tra các điều kiện này giúp hạn chế sai sót khi lựa chọn môi trường hoặc phiên bản ứng dụng.

### Tái sử dụng Deployment Script

Logic triển khai ứng dụng được tổ chức trong Script `scripts/deploy-app.sh`, có thể được thực thi từ Jenkins hoặc sử dụng độc lập.

Script tiếp nhận ba tham số:

```bash
./scripts/deploy-app.sh <application> <environment> <image_tag>
```

Trách nhiệm triển khai được phân chia giữa các thành phần:

| Thành phần | Trách nhiệm |
|---|---|
| Jenkinsfile | Điều phối Pipeline, kiểm tra tham số và cung cấp Credential. |
| Deployment Script | Kiểm tra môi trường thực thi, lựa chọn cấu hình và thực hiện triển khai. |
| Helm Chart | Định nghĩa cấu trúc Kubernetes Resource. |
| Values File | Cung cấp cấu hình triển khai riêng của từng ứng dụng. |

Deployment Script thực hiện kiểm tra lại các tham số đầu vào, Kubernetes Context và sự tồn tại của các file cấu hình cần thiết trước khi gọi Helm.

Đối với môi trường AWS, các ứng dụng được triển khai vào Namespace `bdduong-ns` với Values File tương ứng trong thư mục `values/aws/`.

Phiên bản Container Image được truyền vào Helm thông qua tham số `image.tag`, không yêu cầu chỉnh sửa trực tiếp Values File trong mỗi lần triển khai.

![Shared Continuous Deployment Workflow](./diagrams/05-05-shared-deployment-workflow.svg)

*Hình 5.5. Quy trình triển khai ứng dụng thông qua Shared CD Pipeline.*

### Kết nối Jenkins với Kubernetes

Deployment Agent giao tiếp trực tiếp với Kubernetes API thông qua Helm và kubectl.

Kubeconfig được quản lý dưới dạng Secret File Credential trong Jenkins và chỉ được cung cấp cho môi trường thực thi trong Stage Deploy Application thông qua biến môi trường `KUBECONFIG`.

Deployment Script kiểm tra Kubernetes Context hiện tại trước khi thực hiện các thao tác triển khai. Đối với AWS, Context được sử dụng bởi CD Pipeline là `lacdau-aws`.

Cơ chế xác thực và phân quyền Kubernetes được trình bày chi tiết tại mục 5.11.

### Kiểm tra kết quả triển khai

Quá trình triển khai sử dụng `helm upgrade --install`, cho phép sử dụng chung một quy trình cho cả lần triển khai đầu tiên và những lần cập nhật ứng dụng tiếp theo.

Helm được cấu hình chờ các Kubernetes Resource đạt trạng thái sẵn sàng trong thời gian giới hạn.

Sau khi Helm thực thi thành công, Deployment Script tiếp tục sử dụng `kubectl rollout status` để kiểm tra quá trình cập nhật Deployment.

Các thông tin về Deployment, Service, Pod và Container Image được ghi nhận trong Jenkins Build Log để hỗ trợ kiểm tra kết quả triển khai.

Ngoài ra, Build Display Name được thiết lập theo Build Number, môi trường triển khai và Image Tag, giúp nhận diện các lần triển khai trực tiếp từ Jenkins Build History.

Cơ chế xử lý lỗi và Rollback trong quá trình triển khai được trình bày tại mục 5.10.

## 5.10. Tự động hóa triển khai và Rollback

### Tự động kích hoạt CD có điều kiện

Bên cạnh khả năng thực thi CI và CD độc lập, hệ thống hỗ trợ tự động kích hoạt CD Pipeline sau khi CI hoàn thành thành công.

Mỗi CI Job được bổ sung tham số `AUTO_DEPLOY` với giá trị mặc định là `false`, cho phép người vận hành lựa chọn có thực hiện triển khai ngay sau quá trình Build hay không.

| Điều kiện | Hành vi |
|---|---|
| CI thất bại hoặc Unstable | Không kích hoạt CD. |
| CI thành công, AUTO_DEPLOY = false | Hoàn thành CI và lưu trữ Image trên Registry. |
| CI thành công, AUTO_DEPLOY = true | Kích hoạt CD Job tương ứng. |

Cơ chế kích hoạt được thực hiện trong phần `post` của CI Pipeline với điều kiện `success`.

Đối với Auth Server và Backend, môi trường cơ sở dữ liệu kiểm thử được thu hồi trước khi kích hoạt CD.

### Duy trì tính độc lập giữa CI và CD

Khi tự động kích hoạt CD, CI Pipeline truyền hai tham số:

- `ENVIRONMENT`: Môi trường triển khai tương ứng.
- `IMAGE_TAG`: Phiên bản Container Image vừa được phát hành.

CD Pipeline được kích hoạt bất đồng bộ thông qua cấu hình `wait: false`. CI không cần chờ quá trình triển khai hoàn thành và kết quả thực thi của CD không làm thay đổi kết quả CI đã hoàn thành.

Cách tiếp cận này cho phép hệ thống tự động hóa quá trình triển khai mà vẫn duy trì sự độc lập giữa hai Pipeline.

Người vận hành cũng có thể trực tiếp kích hoạt CD Job với một Image Tag đã được phát hành trước đó mà không cần thực hiện lại CI.

![Automated Deployment and Failure Handling](./diagrams/05-06-deployment-failure-handling.svg)

*Hình 5.6. Cơ chế tự động kích hoạt CD và xử lý lỗi triển khai.*

### Xử lý lỗi triển khai tự động

Để hạn chế ảnh hưởng của các lần triển khai thất bại, Deployment Script sử dụng cơ chế Atomic Deployment của Helm.

Các tùy chọn được sử dụng trong quá trình triển khai bao gồm:

| Tùy chọn | Mục đích |
|---|---|
| `--atomic` | Tự động xử lý Helm Release khi quá trình triển khai thất bại. |
| `--wait` | Chờ các Kubernetes Resource đạt trạng thái sẵn sàng. |
| `--timeout 5m` | Giới hạn thời gian chờ của các thao tác Kubernetes trong Helm. |

Hành vi xử lý lỗi phụ thuộc vào trạng thái của Helm Release:

- Đối với lần cài đặt đầu tiên, Helm thực hiện gỡ bỏ bản cài đặt thất bại.
- Đối với quá trình cập nhật một Release đã tồn tại, Helm thực hiện Rollback về phiên bản triển khai thành công trước đó nếu quá trình Upgrade thất bại.

Deployment Script vẫn trả về trạng thái lỗi khi Helm Upgrade thất bại, kể cả khi quá trình Rollback được thực hiện thành công. Nhờ đó, Jenkins ghi nhận chính xác kết quả của lần triển khai thay vì đánh dấu thành công chỉ vì hệ thống đã được khôi phục.

Do sử dụng chung Deployment Script, cả ba CD Pipeline đều áp dụng cơ chế xử lý lỗi này.

### Khôi phục phiên bản ứng dụng

Bên cạnh cơ chế Rollback tự động của Helm, hệ thống hỗ trợ triển khai lại phiên bản ứng dụng trước đó thông qua CD Pipeline hiện tại.

Người vận hành có thể lựa chọn một Image Tag đã được phát hành và thực hiện lại quá trình triển khai mà không cần xây dựng lại ứng dụng.

Trong trường hợp cần khôi phục cả Manifest và cấu hình được quản lý bởi Helm Release, có thể sử dụng lịch sử Helm Revision và thực hiện Helm Rollback trực tiếp.

Hệ thống không xây dựng một Rollback Pipeline riêng do CD Pipeline hiện tại đã hỗ trợ lựa chọn phiên bản Container Image cần triển khai.

Phạm vi Rollback tập trung vào Container Image và các Kubernetes Resource được quản lý bởi Helm Release. Dữ liệu PostgreSQL, Secret và ConfigMap được quản lý bên ngoài Release không thuộc phạm vi khôi phục tự động của cơ chế này.
## 5.11. Xác thực và phân quyền Pipeline

### Chiến lược xác thực

Trong quá trình thực thi CI/CD, Jenkins cần truy cập GitHub để lấy mã nguồn, Amazon ECR để phát hành Container Image và Kubernetes API để triển khai ứng dụng.

Cơ chế xác thực được lựa chọn riêng theo từng hệ thống:

| Hệ thống | Cơ chế xác thực | Mục đích |
|---|---|---|
| GitHub | SSH Deploy Key | Truy cập mã nguồn và cấu hình triển khai. |
| Amazon ECR | EC2 IAM Instance Role | Xác thực và phát hành Container Image. |
| Amazon EKS | ServiceAccount Token và Kubeconfig | Triển khai và quản lý ứng dụng trên Kubernetes. |

Thông tin xác thực được quản lý độc lập với mã nguồn và không được khai báo trực tiếp trong Jenkinsfile.

### Xác thực GitHub Repository

Hai cặp SSH Key sử dụng thuật toán ED25519 được tạo riêng cho Application Repository và Infrastructure Repository.

Public Key được đăng ký dưới dạng GitHub Deploy Key, trong khi Private Key được lưu trữ trong Jenkins Credentials Store.

| Credential ID | Repository |
|---|---|
| `lacdau-github-ssh` | `buiduong2/project-2024` |
| `lacdau-infra-github-ssh` | `buiduong2/VTI-DepOps` |

CI Pipeline sử dụng Credential của Application Repository để lấy mã nguồn ứng dụng. CD Pipeline sử dụng Credential của Infrastructure Repository để lấy cấu hình và Script triển khai.

Việc sử dụng Credential riêng cho từng Repository giúp phân tách phạm vi truy cập và quản lý thông tin xác thực độc lập.

### Xác thực Amazon ECR

CI Agent sử dụng IAM Instance Role được gắn với Jenkins EC2 để xác thực với AWS mà không cần lưu trữ AWS Access Key cố định trong Jenkins.

AWS CLI sử dụng thông tin xác thực tạm thời của Instance Role để lấy ECR Authorization Token. Token được truyền vào Docker thông qua cơ chế `password-stdin` trước khi thực hiện Image Push.

Pipeline sử dụng một thư mục Docker Configuration tạm thời thông qua biến môi trường `DOCKER_CONFIG`. Thư mục này được thu hồi khi kết thúc Shell Script nhằm hạn chế lưu lại thông tin xác thực trên môi trường thực thi.

Phạm vi quyền truy cập ECR được kiểm soát bởi IAM Policy đã trình bày tại mục 3.4.

### Xác thực và phân quyền Kubernetes

Thay vì sử dụng Kubeconfig của tài khoản quản trị Kubernetes, CD Pipeline sử dụng một ServiceAccount riêng với quyền hạn được giới hạn trong Namespace triển khai.

Các tài nguyên RBAC được tổ chức như sau:

| Thành phần | Tên |
|---|---|
| Namespace | `bdduong-ns` |
| ServiceAccount | `jenkins-deployer` |
| Role | `jenkins-deployer` |
| RoleBinding | `jenkins-deployer` |
| Token Secret | `jenkins-deployer-token` |

RoleBinding liên kết ServiceAccount với Role trong Namespace `bdduong-ns`.

Các quyền được cấp dựa trên những thao tác cần thiết trong quá trình triển khai và kiểm tra trạng thái ứng dụng bằng Helm và kubectl.

| Resource | Phạm vi quyền | Mục đích |
|---|---|---|
| Deployments | Đọc, tạo, cập nhật và xóa | Triển khai và cập nhật ứng dụng. |
| Services | Đọc, tạo, cập nhật và xóa | Quản lý Service thuộc Helm Release. |
| Secrets | Đọc, tạo, cập nhật và xóa | Quản lý dữ liệu Helm Release. |
| Pods | Đọc và theo dõi | Kiểm tra trạng thái ứng dụng. |
| ReplicaSets | Đọc và theo dõi | Kiểm tra trạng thái Deployment. |

Cách tổ chức này giúp Jenkins thực hiện các thao tác triển khai cần thiết mà không yêu cầu quyền quản trị toàn bộ Kubernetes Cluster.

### Quản lý Kubernetes Credential

Do Kubeconfig chứa ServiceAccount Token, file cấu hình này không được lưu trữ trong Git Repository.

Thay vào đó, dự án quản lý các RBAC Manifest và Script `scripts/generate-jenkins-kubeconfig.sh` trong Repository. Script sử dụng thông tin xác thực từ Kubernetes để tạo Kubeconfig khi cần thiết.

Cách tiếp cận này cho phép lưu trữ và tái sử dụng quy trình tạo Kubeconfig mà không đưa giá trị Credential thực tế vào mã nguồn.

Kubeconfig được tạo sử dụng Context `lacdau-aws` và danh tính:

```text
system:serviceaccount:bdduong-ns:jenkins-deployer
```

File Kubeconfig sau đó được lưu trữ trong Jenkins dưới dạng Secret File Credential với ID `lacdau-aws-kubeconfig`.

Trong Stage Deploy Application, Jenkins sử dụng `withCredentials` để cung cấp file xác thực cho Deployment Agent thông qua biến môi trường `KUBECONFIG`.

Deployment Agent sử dụng Credential đã được chuẩn bị từ trước, không cần tạo lại ServiceAccount Token hoặc Kubeconfig trong mỗi lần thực thi CD Pipeline.

![Pipeline Authentication and Authorization](./diagrams/05-07-pipeline-authentication-authorization.svg)

*Hình 5.7. Cơ chế xác thực và phân quyền của Jenkins CI/CD.*

### Phạm vi và giới hạn bảo mật

Quyền truy cập được phân chia theo chức năng của từng nhóm Agent. Deployment Agent không được gắn Docker Socket do chỉ cần sử dụng Helm và kubectl để tương tác với Kubernetes API.

Tuy nhiên, Java Agent và Frontend Agent vẫn cần quyền truy cập Docker Engine để xây dựng Container Image và hỗ trợ cấp phát môi trường kiểm thử. Quyền truy cập Docker Socket mang lại quyền hạn lớn đối với Docker Host.

Đối với Kubernetes, ServiceAccount sử dụng Token dài hạn và chưa có cơ chế tự động luân chuyển Token. Quyền quản lý Secret cũng được cấp trên toàn bộ Namespace để đáp ứng yêu cầu quản lý Helm Release.

Các cơ chế hiện tại giúp phân tách thông tin xác thực và giới hạn phạm vi quyền theo chức năng, nhưng chưa đảm bảo sự cô lập bảo mật hoàn toàn giữa các Pipeline thực thi trên cùng Jenkins EC2.



# Chương 6. Kiểm chứng, đánh giá và kết luận

## 6.1. Chiến lược kiểm chứng hệ thống

Quá trình kiểm chứng được thực hiện trên môi trường AWS nhằm đánh giá khả năng cấp phát hạ tầng, duy trì dữ liệu, thực thi CI/CD, triển khai ứng dụng và xử lý lỗi trong quá trình cập nhật.

| Phạm vi | Mục tiêu kiểm chứng |
|---|---|
| Hạ tầng AWS | Tài nguyên được cấp phát theo cấu hình Terraform. |
| Jenkins | Khả năng tái tạo máy chủ và duy trì dữ liệu. |
| Continuous Integration | Kiểm thử, Build và phát hành Container Image. |
| Continuous Deployment | Triển khai ứng dụng và xác nhận trạng thái hoạt động. |
| PostgreSQL | Khả năng duy trì dữ liệu khi thay thế Pod. |
| Rollback | Khả năng khôi phục phiên bản ứng dụng khi triển khai thất bại. |
| Tài nguyên | Mức sử dụng tài nguyên của Jenkins trong quá trình thực thi Pipeline. |

Kết quả kiểm chứng được đánh giá trong phạm vi triển khai của đồ án, không nhằm kiểm chứng hiệu năng hoặc khả năng đáp ứng đầy đủ các yêu cầu vận hành Production.

## 6.2. Kiểm chứng cấp phát hạ tầng AWS

Hạ tầng AWS thuộc phạm vi quản lý của đồ án được cấp phát thành công bằng ba Terraform Root Module độc lập.

| Root Module | Tài nguyên quản lý | Số lượng |
|---|---|---:|
| Storage | Persistent EBS | 1 |
| Compute | EC2, IAM, Security Group và EBS Attachment | 9 |
| Networking | Route 53 DNS Record | 3 |
| **Tổng cộng** | | **13** |

![Kết quả kiểm tra Terraform State](./evidence/06-01-terraform-state.png)

*Hình 6.1. Danh sách tài nguyên trong Terraform State của ba Root Module.*

Sau khi hoàn thành triển khai, Terraform Plan được thực hiện lại trên cả ba Root Module. Kết quả đều trả về `No changes`, xác nhận không có thay đổi cần thực hiện giữa cấu hình Terraform và hạ tầng thực tế tại thời điểm kiểm chứng.

![Kết quả kiểm tra Terraform Plan](./evidence/06-02-terraform-plan.png)

*Hình 6.2. Kết quả kiểm tra Terraform Plan của ba Root Module.*

## 6.3. Kiểm chứng CI/CD và kiểm thử tự động

Quá trình kiểm chứng CI/CD được thực hiện trên môi trường Jenkins AWS. Cả ba ứng dụng được kiểm thử, Build, phát hành Container Image lên Amazon ECR và triển khai thành công trên EKS.

| Ứng dụng | CI Build | CD Build | Kết quả |
|---|---|---|---|
| Auth Server | #2 | #3 | SUCCESS |
| Backend | #2 | #3 | SUCCESS |
| Dashboard | #2 | #3 | SUCCESS |

Các Container Image được phát hành từ cùng Git Commit `d546d5b`, sử dụng Image Tag tương ứng với tên ứng dụng và CI Build Number.

![Kết quả thực thi các CI/CD Job](./evidence/06-03-jenkins-jobs.png)

*Hình 6.3. Kết quả thực thi CI/CD của ba ứng dụng trên Jenkins.*

### Kiểm chứng CI và kiểm thử tự động

Backend CI được sử dụng làm minh chứng cho quá trình chuẩn bị PostgreSQL kiểm thử, thực thi Maven Verify, lưu Artifact, Build và phát hành Container Image.

Kết quả Build #2 cho thấy toàn bộ các Stage hoàn thành thành công và không ghi nhận Test Case thất bại.

![Kết quả Backend CI](./evidence/06-04-backend-ci.png)

*Hình 6.4. Kết quả thực thi Backend CI và Test Result Trend.*

### Kiểm chứng Continuous Deployment

Backend CD Build #3 triển khai thành công Image `lacdau-backend-ci-2-d546d5b` trên AWS EKS.

![Kết quả Backend CD](./evidence/06-05-backend-cd.png)

*Hình 6.5. Lịch sử thực thi và kết quả các Stage của Backend CD.*

Build #2 thất bại trong hình trên thuộc kịch bản kiểm chứng Automatic Rollback được trình bày tại mục 6.5.

### Kiểm chứng vòng đời Dynamic Agent

Trong quá trình thực thi Backend CI, Java Agent và PostgreSQL Test Container được khởi tạo để phục vụ Build và kiểm thử.

Sau khi CI/CD hoàn thành, các Container tạm thời được thu hồi và chỉ còn Jenkins Controller Container hoạt động trên máy chủ.

![Vòng đời Dynamic Agent và PostgreSQL Test Container](./evidence/06-06-docker-agent-lifecycle.png)

*Hình 6.6. Trạng thái Docker Container trong và sau quá trình thực thi CI/CD.*

## 6.4. Kiểm chứng triển khai và vận hành ứng dụng

Sau khi các CD Pipeline hoàn thành, toàn bộ ứng dụng và PostgreSQL được triển khai thành công trên Amazon EKS.

| Thành phần | Kubernetes Resource | Trạng thái |
|---|---|---|
| Auth Server | Deployment | 1/1 Ready |
| Backend | Deployment | 1/1 Ready |
| Dashboard | Deployment | 1/1 Ready |
| PostgreSQL | StatefulSet | 1/1 Ready |

Tại thời điểm kiểm chứng, cả bốn Pod đều ở trạng thái Running, không ghi nhận Container Restart. PostgreSQL PVC ở trạng thái Bound và cả bốn Helm Release đều có trạng thái Deployed.

![Trạng thái triển khai hệ thống trên EKS](./evidence/06-07-kubernetes-workloads.png)

*Hình 6.7. Kết quả triển khai hệ thống Lacdau trên Amazon EKS.*

### Kiểm chứng hoạt động của ứng dụng

Dashboard được truy cập thông qua tên miền đã cấu hình trên AWS. Quá trình đăng nhập được thực hiện thông qua Auth Server.

![Giao diện đăng nhập](./evidence/06-08-auth-login.png)

*Hình 6.8. Giao diện xác thực người dùng thông qua Auth Server.*

Sau khi xác thực thành công, Dashboard có thể truy cập API của Backend để hiển thị dữ liệu sản phẩm.

![Giao diện quản lý sản phẩm](./evidence/06-09-dashboard-products.png)

*Hình 6.9. Giao diện quản lý sản phẩm.*

Chức năng truy xuất dữ liệu người dùng từ Auth Server cũng được kiểm tra thông qua giao diện quản trị.

![Giao diện quản lý người dùng](./evidence/06-10-dashboard-users.png)

*Hình 6.10. Giao diện quản lý người dùng.*

Kết quả kiểm chứng cho thấy Dashboard, Auth Server, Backend và PostgreSQL phối hợp hoạt động trong các luồng xác thực và truy xuất dữ liệu đã kiểm tra.

Khả năng duy trì dữ liệu PostgreSQL cũng được xác nhận sau khi thay thế Pod mà không cần khôi phục lại Database Dump.

## 6.5. Kiểm chứng xử lý lỗi và Rollback

### Kịch bản kiểm chứng

Để kiểm chứng khả năng xử lý lỗi trong quá trình triển khai, Backend CD Pipeline được kích hoạt với một Container Image Tag không tồn tại trên Amazon ECR.

| Thông số | Giá trị |
|---|---|
| Image Tag đang hoạt động | `lacdau-backend-ci-2-d546d5b` |
| Image Tag kiểm thử | `lacdau-backend-ci-999999-deadbee` |
| Helm Revision trước kiểm thử | 4 |
| Deployment Timeout | 5 phút |

![Trạng thái Backend trước khi kiểm thử Rollback](./evidence/06-11-before-rollback.png)

*Hình 6.11. Trạng thái Backend trước khi triển khai Image không hợp lệ.*

### Kết quả xử lý lỗi

Trong quá trình triển khai, Backend Pod mới không thể tải Container Image và xuất hiện trạng thái `ErrImagePull` và `ImagePullBackOff`.

Sau khi vượt quá thời gian chờ triển khai, Helm tự động Rollback về Revision thành công trước đó. Pod mới bị thu hồi, trong khi Backend Pod cũ vẫn duy trì trạng thái Running và Ready.

| Helm Revision | Trạng thái | Nội dung |
|---|---|---|
| 4 | Superseded | Phiên bản hoạt động trước kiểm thử |
| 5 | Failed | Triển khai Image không tồn tại |
| 6 | Deployed | Rollback về Revision 4 |

![Kết quả Automatic Rollback](./evidence/06-12-after-rollback.png)

*Hình 6.12. Trạng thái Backend Pod và Helm History trong quá trình xử lý lỗi.*

### Kiểm chứng khả năng truy cập ứng dụng

Postman Collection Runner được sử dụng để gửi các HTTP Request định kỳ đến Backend API `/api/categories` trong thời gian triển khai và Rollback.

| Thông số | Kết quả |
|---|---:|
| Tổng số Request kiểm thử | 250 |
| Request thành công | 250 |
| Request thất bại | 0 |
| Thời gian kiểm thử | 8 phút 37 giây |
| Tỷ lệ thành công quan sát được | 100% |

![Kết quả kiểm thử bằng Postman](./evidence/06-13-rollback-postman.png)

*Hình 6.13. Kết quả kiểm tra khả năng truy cập


## 6.6. Kiểm chứng thay thế Jenkins EC2 và duy trì dữ liệu

### Mục tiêu kiểm chứng

Kiểm chứng khả năng thay thế máy chủ Jenkins mà không làm mất cấu hình và lịch sử thực thi, thông qua việc quản lý độc lập tài nguyên tính toán và lưu trữ bằng Terraform.

### Quá trình thực hiện

Trước khi thay thế EC2, tiến hành kiểm tra Instance ID, EBS Volume ID và trạng thái liên kết giữa hai tài nguyên.

![Trạng thái EC2 và EBS trước khi thay thế](./evidence/06-14-before-ec2-replacement.png)

*Hình 6.14. Trạng thái EC2 và EBS trước khi thay thế.*

Sử dụng Terraform với tùy chọn `-replace=aws_instance.jenkins` để thay thế Jenkins EC2. Terraform thực hiện tạo lại EC2 Instance và Volume Attachment mà không thay thế EBS Volume chứa dữ liệu Jenkins.

![Kết quả Terraform Plan và Apply](./evidence/06-15-ec2-replacement.png)

*Hình 6.15. Kết quả thay thế Jenkins EC2 bằng Terraform.*

Sau khi Terraform Apply hoàn thành, tiến hành kiểm tra lại thông tin tài nguyên.

| Thông tin | Trước thay thế | Sau thay thế |
|---|---|---|
| EC2 Instance ID | `i-0fd3ddc7e99a1dfd8` | `i-093c98cc0577edf2b` |
| EBS Volume ID | `vol-0e448bebc8dcef6ba` | Không thay đổi |
| EBS State | in-use | in-use |

![Trạng thái EC2 và EBS sau khi thay thế](./evidence/06-16-after-ec2-replacement.png)

*Hình 6.16. EBS Volume ban đầu được gắn vào EC2 mới.*

EC2 mới tự động thực hiện quá trình Bootstrap để chuẩn bị môi trường Jenkins và mount lại EBS Volume. Sau khi kiểm tra lưu trữ thành công, Jenkins Controller được khởi động thông qua systemd.

### Kết quả kiểm chứng

![Giao diện Jenkins sau khi thay thế EC2](./evidence/06-17-jenkins-recovery.png)

*Hình 6.17. Giao diện Jenkins sau khi thay thế EC2.*

Kết quả ghi nhận:

- EC2 Instance được thay thế thành công.
- EBS Volume chứa Jenkins Home được giữ nguyên và gắn lại vào EC2 mới.
- Jenkins Controller được khởi động thành công.
- Sáu CI/CD Jobs và các kết quả Build trước đó vẫn được giữ nguyên.
- Không cần tạo lại Jobs hoặc import lại cấu hình để truy cập Jenkins.

Kết quả kiểm chứng cho thấy việc tách tài nguyên tính toán và lưu trữ giúp Jenkins có thể khôi phục hoạt động sau khi thay thế máy chủ mà vẫn duy trì dữ liệu đã lưu trữ.

Quá trình kiểm chứng chưa bao gồm tình huống mất hoặc hư hỏng EBS Volume và chưa thực hiện lại toàn bộ Pipeline sau khi thay thế EC2.

## 6.7. Hạn chế và hướng phát triển

### Hạn chế

Mặc dù hệ thống đã hoàn thành các mục tiêu triển khai và kiểm chứng, kiến trúc hiện tại vẫn còn một số hạn chế:

- Jenkins sử dụng một Controller duy nhất, chưa có cơ chế đảm bảo tính sẵn sàng cao.
- Các thành phần ứng dụng và PostgreSQL được triển khai với một replica, chưa kiểm chứng khả năng mở rộng và chịu tải.
- Terraform State được quản lý cục bộ, chưa sử dụng Remote Backend.
- Quá trình thay thế Jenkins EC2 đã được kiểm chứng nhưng chưa kiểm chứng khả năng phục hồi khi mất hoặc hư hỏng EBS Volume.
- Cơ chế Rollback đã được kiểm chứng đối với lỗi triển khai Container Image, chưa bao gồm các thay đổi cấu trúc và dữ liệu cơ sở dữ liệu.

### Hướng phát triển

- Sử dụng Terraform Remote Backend để quản lý State tập trung.
- Xây dựng cơ chế sao lưu và phục hồi dữ liệu Jenkins và PostgreSQL.
- Hoàn thiện cấu hình đảm bảo tính sẵn sàng cao và khả năng mở rộng của ứng dụng.
- Mở rộng các kịch bản kiểm thử tải, xử lý sự cố và phục hồi hệ thống.

## 6.8. Kết luận

Đồ án đã xây dựng và kiểm chứng thành công quy trình triển khai ứng dụng Lacdau trên AWS, kết hợp Infrastructure as Code, Jenkins, Docker, Kubernetes và Helm.

Các kết quả đạt được bao gồm:

- Quản lý hạ tầng AWS bằng Terraform, phân tách tài nguyên tính toán, lưu trữ và cấu hình mạng.
- Tự động hóa quá trình chuẩn bị môi trường Jenkins trên EC2.
- Xây dựng các Pipeline CI/CD độc lập cho Dashboard, Auth Server và Backend.
- Tự động kiểm thử, đóng gói và phân phối Container Image thông qua Amazon ECR.
- Triển khai và vận hành ứng dụng trên Amazon EKS bằng Helm.
- Kiểm chứng khả năng tự động Rollback khi triển khai thất bại.
- Kiểm chứng khả năng thay thế Jenkins EC2 mà vẫn duy trì dữ liệu và lịch sử thực thi.

Kết quả thực nghiệm cho thấy hệ thống đáp ứng các mục tiêu đề ra của đồ án, giảm các thao tác triển khai thủ công, tăng tính nhất quán và khả năng tái lập hạ tầng, đồng thời tạo nền tảng cho việc mở rộng và hoàn thiện quy trình DevOps trong tương lai.