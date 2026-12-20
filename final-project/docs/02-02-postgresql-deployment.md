# Phase 02.02 — PostgreSQL Deployment & Data Restoration

**Date:** 2026-12-20  
**Status:** Completed  
**Environment:** Local Kind Cluster

## 1. Database Configuration

| Property | Value |
|---|---|
| Namespace | lacdau |
| Helm release | postgres |
| Helm chart | Bitnami PostgreSQL 18.12.24 |
| PostgreSQL version | 18.7 |
| Architecture | Standalone |
| Database | lacdau |
| Database user | postgres |
| Service | postgres:5432 |
| Storage class | standard |
| Storage capacity | 2Gi |
| Access mode | ReadWriteOnce |

## 2. Implementation

- Created the application namespace.
- Configured database credentials using an existing Kubernetes Secret.
- Configured local PostgreSQL Helm values.
- Pinned the PostgreSQL container image by digest.
- Used Kubernetes image pulling with `IfNotPresent` instead of manual image preloading.
- Deployed PostgreSQL as a StatefulSet with persistent storage.
- Copied the database seed dump into `database/seed/`.
- Restored the database using `pg_restore` through `kubectl exec`.
- Separated database deployment from data restoration.

## 3. Implementation Files

- `scripts/create-namespace.sh`
- `scripts/apply-secrets.sh`
- `scripts/deploy-postgres.sh`
- `scripts/restore-database.sh`
- `values/local/postgres.yaml`
- `envs/local/db.env.example`

Database credentials and dump files are excluded from Git.

## 4. Deployment Commands

```bash
./scripts/create-namespace.sh
./scripts/apply-secrets.sh
./scripts/deploy-postgres.sh
./scripts/restore-database.sh
```

## 5. Validation Results

| Validation | Result |
|---|---|
| Helm release | Deployed |
| StatefulSet readiness | 1/1 |
| Database connection | Passed |
| PersistentVolumeClaim | Bound |
| Schema restoration | 34 tables |
| Product records | 902 |
| User records | 200 |
| Order records | 100 |
| Pod recreation | Passed |
| Data persistence | Passed |

The PostgreSQL 17.11 dump was successfully restored into PostgreSQL 18.7.

The PostgreSQL Pod was deleted and automatically recreated by the StatefulSet. The original persistent volume was retained, and the validated record counts remained unchanged.

## 6. Limitations

- Local storage is node-dependent and does not provide database high availability.
- Persistence was validated against Pod recreation, not node or cluster loss.
- The local environment uses the PostgreSQL administrator account.
- Password authentication is configured, but invalid-password rejection has not been explicitly tested.
- Database restoration requires the seed dump to be provided separately.

## 7. Result

PostgreSQL is operational and ready for Auth Server and Backend deployment.