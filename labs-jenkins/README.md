```yaml
chat-support-helm/
├── charts/
│   ├── postgresql/                 # Helm chart triển khai PostgreSQL
│   └── web-app/                    # Helm chart dùng cho Auth, Chat và Chat UI
├── database/
│   └── init/                       # Các file SQL khởi tạo database
│       ├── 01-create-database.sql
│       ├── 02-oauth2-authorization.sql
│       ├── 03-auth-entity-schema.sql
│       └── 04-chat-entity-schema.sql
├── scripts/
│   ├── common.sh                    # Cấu hình và hàm dùng chung
│   ├── apply-secrets.sh             # Tạo hoặc cập nhật Kubernetes Secret
│   ├── deploy-postgres.sh           # Triển khai PostgreSQL
│   └── deploy-apps.sh               # Triển khai các thành phần ứng dụng
└── values/
    ├── postgres.yaml               # Cấu hình PostgreSQL
    ├── auth.yaml                   # Cấu hình Auth Service
    ├── chat.yaml                   # Cấu hình Chat Service
    └── chat-ui.yaml                # Cấu hình Chat UI


```