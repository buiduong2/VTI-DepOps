# 04.06.04 — AWS Credentials Configuration

**Phase:** 04 — AWS Infrastructure Provisioning  
**Status:** Completed  
**Date:** 2026-12-26

## 1. Objective

Configure and validate the authentication mechanisms required by Jenkins to access GitHub repositories, AWS ECR, and the existing AWS EKS cluster.

## 2. GitHub Credentials Configuration

- Generated two dedicated ED25519 SSH key pairs for the application and infrastructure repositories.
- Registered the public keys as GitHub Deploy Keys.
- Validated repository access from the Jenkins EC2 instance.
- Registered the private keys in Jenkins Credentials Store.
- Removed temporary private key files from the EC2 filesystem.
- Validated repository checkout from dynamic Jenkins agents.

| Credential ID | Repository | Type |
|---|---|---|
| lacdau-github-ssh | buiduong2/project-2024 | SSH Private Key |
| lacdau-infra-github-ssh | buiduong2/VTI-DepOps | SSH Private Key |

## 3. AWS ECR Authentication

Configured CI agents to authenticate with AWS ECR through the EC2 IAM Instance Role.

- IAM Role: `bdduong-lacdau-jenkins-role`
- AWS Region: `ap-southeast-1`
- ECR Registry: `040954566426.dkr.ecr.ap-southeast-1.amazonaws.com`
- Authentication: AWS CLI and Docker password-stdin.
- No static AWS access keys were configured in Jenkins.

Validated AWS identity and ECR authentication from both frontend and Java agents.

Temporary Docker authentication directories were removed after validation.

## 4. EKS RBAC Configuration

Reused the existing EKS cluster and assigned namespace.

| Property | Value |
|---|---|
| Cluster | do2606 |
| Namespace | bdduong-ns |
| ServiceAccount | jenkins-deployer |
| Role | jenkins-deployer |
| RoleBinding | jenkins-deployer |
| Token Secret | jenkins-deployer-token |

Created AWS-specific RBAC manifests:

```text
jenkins/rbac/aws/
├── jenkins-deployer.yaml
└── jenkins-deployer-token.yaml
```

The Role grants the following permissions:

| Resource | Permissions |
|---|---|
| Deployments | get, list, watch, create, update, patch, delete |
| Services | get, list, watch, create, update, patch, delete |
| Secrets | get, list, watch, create, update, patch, delete |
| Pods | get, list, watch |
| ReplicaSets | get, list, watch |

Performed server-side dry-run validation before applying the manifests.

Validated namespace-scoped authorization using ServiceAccount impersonation.

## 5. ServiceAccount Token and Kubeconfig

Created a ServiceAccount Token Secret and retrieved the generated authentication data.

Generated a dedicated kubeconfig containing:

- EKS API Server endpoint.
- CA certificate data.
- ServiceAccount authentication token.
- Target namespace.
- Context: `lacdau-aws`.

Validated authentication using the generated kubeconfig independently of the management kubeconfig.

The authenticated identity was:

```text
system:serviceaccount:bdduong-ns:jenkins-deployer
```

## 6. Kubeconfig Generation Automation

Implemented a reusable kubeconfig generation script:

```text
scripts/generate-jenkins-kubeconfig.sh
```

Git commit: `3ab96a5`

The script supports:

- Source Kubernetes context selection.
- Target namespace and context configuration.
- ServiceAccount and token Secret validation.
- API Server endpoint override.
- Secure temporary file generation.
- File permission enforcement.
- Authentication validation when no endpoint override is provided.
- Existing output file protection.

Validated successful kubeconfig generation on AWS.

Verified overwrite protection by comparing file checksums before and after a rejected generation attempt.

The existing file remained unchanged, and the script returned exit code 1.

## 7. Jenkins EKS Credential

Transferred the generated kubeconfig through SCP and imported it into Jenkins through the SSH tunnel.

| Property | Value |
|---|---|
| Credential ID | lacdau-aws-kubeconfig |
| Credential Type | Secret File |
| Scope | Global |
| Context | lacdau-aws |

The deployment agent receives the kubeconfig through the Jenkins `withCredentials` binding and the `KUBECONFIG` environment variable.

No administrative kubeconfig or ServiceAccount token was committed to the repository.

## 8. Final Credentials Validation

Extended the existing Jenkins validation job:

```text
lacdau-credentials-validation
```

| Stage | Agent | Result |
|---|---|---|
| Validate Application Repository | frontend | PASSED |
| Validate Infrastructure Repository | deployment | PASSED |
| Validate Frontend ECR Authentication | frontend | PASSED |
| Validate Java ECR Authentication | java | PASSED |
| Validate EKS Access | deployment | PASSED |

Final pipeline result: **SUCCESS**

### EKS Authorization Results

| Operation | Expected | Actual |
|---|---|---|
| Authenticate as jenkins-deployer | Allowed | Allowed |
| Create Deployments | Allowed | Allowed |
| Patch Deployments | Allowed | Allowed |
| Create Services | Allowed | Allowed |
| Create Secrets | Allowed | Allowed |
| List Deployments, Services, and Pods | Allowed | Allowed |
| List Helm releases | Allowed | Allowed |
| Delete Nodes | Denied | Denied |
| Create Deployments in default namespace | Denied | Denied |
| Create Roles | Denied | Denied |

## 9. Limitations and Security Considerations

- A long-lived ServiceAccount token is used for the lab environment.
- Automatic token rotation is not implemented.
- Secret permissions are namespace-scoped but remain broad to support Helm release management.
- Git SSH host verification uses the accept-first-connection strategy.
- Dynamic build agents inherit the EC2 IAM Instance Role.
- The kubeconfig generation script has been validated on AWS but not yet regression-tested on Kind.
- Actual ECR image push and Helm application deployment will be validated in subsequent phases.
- Temporary kubeconfig cleanup and final agent container cleanup require confirmation.

## 10. Outcome

Jenkins authentication and authorization have been successfully configured and validated for GitHub, AWS ECR, and AWS EKS.

The AWS Jenkins environment is ready for pipeline job configuration.