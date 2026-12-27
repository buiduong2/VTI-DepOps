# Phase 04.08 — Automated Jenkins Provisioning

## 1. Objective

Automate Jenkins host provisioning using Terraform and EC2 User Data, validate EC2 replacement with persistent Jenkins data, and reduce root EBS capacity.

## 2. Terraform Configuration

Updated the compute configuration:

- Added `templates/user-data.sh.tftpl`.
- Configured `user_data` using Terraform `templatefile()`.
- Enabled `user_data_replace_on_change`.
- Added `bootstrap_git_revision` with full Git commit SHA validation.
- Reduced root EBS capacity from 30 GiB to 20 GiB.
- Retained the existing 20 GiB persistent EBS volume.

Bootstrap revision:

`867ef4feaecd3559a70f16fedcff77abe1febd16`

The User Data script installs Git, clones the infrastructure repository, checks out the specified revision, and executes the existing Jenkins bootstrap script.

Jenkins remains inactive and disabled after provisioning.

## 3. EC2 Replacement

Stopped Jenkins and safely unmounted the persistent filesystem before applying the Terraform replacement plan.

Terraform apply result:

```text
Apply complete! Resources: 2 added, 0 changed, 2 destroyed.
```

| Resource | Before | After |
|---|---|---|
| Instance ID | i-0e097661d4d422140 | i-0fd3ddc7e99a1dfd8 |
| Instance type | t3.medium | t3.medium |
| Root EBS | 30 GiB | 20 GiB |
| Persistent EBS | 20 GiB | 20 GiB |
| Persistent volume ID | vol-0e448bebc8dcef6ba | Unchanged |
| IAM instance profile | Existing | Unchanged |
| Security group | Existing | Unchanged |

Total provisioned EBS capacity was reduced from 50 GiB to 40 GiB.

## 4. Automated Bootstrap Validation

Cloud-init completed successfully without manual bootstrap execution.

```text
[USER-DATA] Jenkins provisioning completed
status: done
```

Instance initialization completed approximately 519 seconds after boot.

Validated:

- Expected Git revision checked out.
- Docker Engine installed and running.
- Docker Compose v2.24.7 installed.
- All four Jenkins Docker images built.
- Jenkins systemd service installed.
- Jenkins service remained inactive and disabled.

## 5. Persistent Storage Validation

The existing persistent EBS volume was attached and mounted automatically.

| Property | Result |
|---|---|
| Volume ID | vol-0e448bebc8dcef6ba |
| Filesystem | ext4 |
| UUID | a7133a93-2b73-46fd-b9c8-f652dc8896a2 |
| Mount point | /mnt/jenkins-data |
| Jenkins Home size | 274 MiB |
| Ownership | 1000:1000 |
| Permissions | 750 |
| Existing jobs | 8 |
| Persistence marker | Retained |

No filesystem initialization or backup restoration was required.

## 6. Jenkins Runtime Validation

Started Jenkins using the generated systemd service and accessed the controller through an SSH tunnel.

### 6.1 Agent Regression Testing

Pipeline: `lacdau-agent-validation`

Result: SUCCESS

Validated:

- Frontend, Java, and deployment agent provisioning.
- Docker socket access from build agents.
- Docker socket isolation for deployment agents.
- Docker host group permissions.
- npm and Maven cache write permissions.
- Required build and deployment tools.

### 6.2 Credentials Regression Testing

Pipeline: `lacdau-credentials-validation`

Result: SUCCESS

Validated:

- AWS environment configuration.
- Application and infrastructure repository access.
- Frontend and Java ECR authentication.
- IAM role authentication through the replacement EC2 instance.
- EKS kubeconfig authentication.
- Namespace-scoped Kubernetes RBAC.
- Restricted Kubernetes operations.
- Helm access.

Existing Jenkins credentials remained functional without reconfiguration.

## 7. Final Infrastructure Validation

After regression testing:

| Property | Result |
|---|---|
| Running containers | Jenkins controller only |
| Agent container cleanup | PASS |
| Root filesystem usage | 4.6 GiB / 20 GiB |
| Available root storage | 16 GiB |
| Total memory | 3.7 GiB |
| Available memory | 2.5 GiB |
| Swap | Disabled |

Named npm and Maven cache volumes were retained. Ten anonymous Docker volumes were observed and left unchanged.

Terraform drift detection:

```text
No changes. Your infrastructure matches the configuration.
Exit code: 0
```

## 8. Test Summary

| Test Case | Description | Result |
|---|---|---|
| TC01 | Configuration implementation | PASS |
| TC02 | Configuration validation | PASS |
| TC03 | Terraform replacement plan | PASS |
| TC04 | Safe shutdown and unmount | PASS |
| TC05 | Terraform apply | PASS |
| TC06 | Cloud-init validation | PASS |
| TC07 | Persistent storage validation | PASS |
| TC08 | Jenkins runtime validation | PASS |

Total: 8/8 passed.

## 9. Limitations

- Persistent EBS loss and backup restoration were not tested.
- Root filesystem capacity under full application CI workloads remains unverified.
- Agent provisioning latency was observed but not measured.
- Anonymous Docker volume cleanup was not performed.
- Application image push and actual EKS deployment remain untested on the replacement instance.
- Changes to the bootstrap revision trigger EC2 replacement. Documentation-only commits should not automatically update the configured bootstrap revision.
- Bootstrap dependencies are not fully pinned to immutable image digests and package versions.

## 10. Conclusion

Jenkins compute infrastructure can now be replaced and provisioned automatically while retaining its persistent application data.

The replacement instance successfully reused existing Jenkins configuration, jobs, credentials, and dynamic agent definitions without manual reinstallation.

Phase status: COMPLETE.