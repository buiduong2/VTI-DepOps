# Phase 05.04 — AWS PostgreSQL Deployment and Database Restoration

## 1. Objective

Prepare the AWS application runtime configuration, deploy PostgreSQL on Amazon EKS, restore the application database, and validate persistent storage behavior.

## 2. Runtime Configuration Preparation

AWS-specific runtime configuration files were prepared using the existing environment templates.

The PostgreSQL password and Dashboard OAuth client secret were regenerated for the AWS environment. Existing external service credentials were reused where applicable.

The following resources were created in the `bdduong-ns` namespace:

| Resource | Type | Data entries |
|---|---|---:|
| postgres-secret | Secret | 1 |
| auth-secret | Secret | 31 |
| backend-secret | Secret | 15 |
| dashboard-config | ConfigMap | 1 |

Resource contents were compared against the corresponding runtime configuration files without exposing credential values.

Runtime configuration files and the database dump were transferred from Homelab to Management EC2 using SCP.

File integrity was verified using SHA-256 checksums. Runtime files were protected with permission mode `600` and excluded from Git tracking.

## 3. Infrastructure Readiness

The initial PostgreSQL deployment was postponed because the shared EKS cluster had no available worker nodes.

On December 31, 2026, infrastructure readiness was verified again.

| Component | Result |
|---|---|
| EKS worker nodes | 15/15 Ready |
| AWS Load Balancer Controller | 2/2 Available |
| CoreDNS | 2/2 Available |
| EBS CSI Controller | 2/2 Available |
| EBS CSI Node | 15 Pods Running |
| Namespace | bdduong-ns — Active |
| StorageClass | auto-ebs-sc |
| Runtime Secrets and ConfigMap | Present |
| Database dump integrity | Verified |

No modifications to the shared EKS infrastructure were required.

## 4. PostgreSQL Deployment

PostgreSQL was deployed from Management EC2 using the existing environment-aware deployment script.

```bash
./scripts/deploy-postgres.sh aws
```

Deployment configuration:

| Parameter | Value |
|---|---|
| Helm release | postgres |
| Chart version | 18.12.24 |
| PostgreSQL version | 18.7 |
| Namespace | bdduong-ns |
| Architecture | Standalone |
| Database | lacdau |
| Service | postgres |
| Service type | ClusterIP |
| Port | 5432 |
| Authentication Secret | postgres-secret |
| StorageClass | auto-ebs-sc |
| Storage capacity | 2 GiB |
| Access mode | ReadWriteOnce |
| Volume binding mode | WaitForFirstConsumer |
| Reclaim policy | Delete |

Deployment completed successfully with Helm revision 1.

The StatefulSet reached 1/1 Ready, and PostgreSQL reported that the database system was ready to accept connections.

## 5. Dynamic EBS Provisioning

The EBS CSI Driver dynamically provisioned persistent storage for PostgreSQL.

| Resource | Identifier |
|---|---|
| PVC | data-postgres-0 |
| PersistentVolume | pvc-cf966dfc-2bc5-4ee6-af10-847114c11449 |
| EBS volume | vol-05d408b8503453e27 |
| PVC status | Bound |
| PV status | Bound |

No manual EBS provisioning or Terraform-managed database volume was required.

## 6. Authentication Validation

The Helm installation notes reported a warning regarding disabled authentication.

The actual PostgreSQL authentication configuration and TCP connection behavior were verified.

| Test | Result |
|---|---|
| Inspect pg_hba.conf | Password authentication rules configured |
| Connect using an invalid password | Rejected |
| Connect using the mounted Secret password | Successful |
| Resolve PostgreSQL Service DNS | Successful |
| Connect to lacdau database | Successful |

The Helm warning did not reflect the observed database authentication behavior.

## 7. Database Restoration

The database dump was restored using the existing restoration script.

```bash
./scripts/restore-database.sh aws
```

Database dump:

```text
database/seed/lacdau-seed.dump
```

SHA-256 checksum:

```text
635918f4bd6071e9a25aa2a9fe58eab47e000e92fdb804b4c87da0a47e369af9
```

The script verified PostgreSQL readiness and checked that the target database did not contain existing public tables before restoration.

Database restoration completed successfully.

The restored database contained 34 public tables.

| Data | Expected | Actual |
|---|---:|---:|
| Tables | 34 | 34 |
| Products | 902 | 902 |
| Users | 200 | 200 |
| Orders | 100 | 100 |

## 8. Database Persistence Validation

A controlled PostgreSQL Pod replacement was performed before deploying application workloads.

```bash
kubectl -n bdduong-ns delete pod postgres-0

kubectl -n bdduong-ns wait \
    --for=condition=Ready \
    pod/postgres-0 \
    --timeout=300s
```

The StatefulSet automatically recreated the PostgreSQL Pod on a different worker node.

| Parameter | Before replacement | After replacement |
|---|---|---|
| Pod name | postgres-0 | postgres-0 |
| Pod UID | d636e571-f75c-4b97-bf07-dab619311e61 | 39291536-d848-4f0c-9b3e-1ac9b6ae0dee |
| Worker node | ip-172-31-0-209 | ip-172-31-7-39 |
| PVC UID | cf966dfc-2bc5-4ee6-af10-847114c11449 | Unchanged |
| PersistentVolume | pvc-cf966dfc-2bc5-4ee6-af10-847114c11449 | Unchanged |
| EBS volume | vol-05d408b8503453e27 | Unchanged |

Data validation after Pod replacement:

| Data | Before | After |
|---|---:|---:|
| Products | 902 | 902 |
| Users | 200 | 200 |
| Orders | 100 | 100 |

The original PVC, PersistentVolume, and EBS volume were reused.

All checked record counts remained unchanged without repeating database restoration.

## 9. Limitations

- PostgreSQL runs as a standalone instance without database-level high availability.
- Pod replacement causes temporary database unavailability.
- The PostgreSQL authentication configuration uses `md5` rules.
- Applications use the PostgreSQL administrative account in the lab environment.
- The StorageClass uses the Delete reclaim policy. Deleting the PVC may result in permanent storage deletion.
- External service credentials reused from the local environment have not yet been validated on AWS.
- The persistence test validates Pod replacement and rescheduling, not disaster recovery or backup restoration.

## 10. Result

AWS PostgreSQL deployment, dynamic EBS provisioning, password authentication, database restoration, and data persistence after Pod replacement were successfully validated.

The database is ready for application deployment through Jenkins CD.

**Status: Completed**

**Validation date: December 31, 2026**