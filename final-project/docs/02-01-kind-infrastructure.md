# Phase 02 — Local Kubernetes & Helm Deployment

## 02.01 — Kind Infrastructure

**Date:** 2026-12-20  
**Status:** In Progress  
**Environment:** Homelab

### 1. Objective

Prepare the local Kubernetes infrastructure for deploying the Lacdau application using Helm.

### 2. Initial State

- Kind, kubectl, Docker, Helm, and cloud-provider-kind are available.
- No existing Kind clusters.
- No active Kubernetes context.
- Project directory initialized at `~/VTI-DepOps/final-project`.
- Existing `web-app` and `postgresql` Helm charts copied from the Chat Support lab.

### 3. Implementation

Prepare the following files:

| File | Purpose |
|---|---|
| `cluster/kind-config.yaml` | Define the Kind cluster topology |
| `scripts/common.sh` | Shared configuration and utility functions |
| `scripts/create-cluster.sh` | Automate cluster creation and context selection |

### 4. Cluster Configuration

- Cluster name: `lacdau`
- Kubernetes context: `kind-lacdau`
- Application namespace: `lacdau`
- Control-plane nodes: 1
- Worker nodes: 2

No additional host port mappings are configured. External access will be handled separately through cloud-provider-kind and an Nginx reverse proxy.

### 5. Script Changes

Reuse the cluster creation pattern from the Chat Support lab.

Changes to `common.sh`:

- Centralize cluster name and namespace configuration.
- Add Kubernetes context validation.
- Retain shared logging and prerequisite validation functions.

Changes to `create-cluster.sh`:

- Use the shared cluster configuration.
- Skip cluster creation if the cluster already exists.
- Select and validate the expected Kubernetes context.
- Display Kubernetes node information after execution.

### 6. Execution and Verification

Create the cluster:

```bash
chmod +x scripts/create-cluster.sh
./scripts/create-cluster.sh
```

Verify the infrastructure:

```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get storageclass
kubectl config current-context

docker ps --filter label=io.x-k8s.kind.cluster=lacdau
```

### 7. Implementation Checklist

- [x] Initialize project directory.
- [x] Reuse existing Helm charts.
- [x] Verify required tools.
- [ ] Prepare cluster configuration.
- [ ] Prepare shared utility script.
- [ ] Prepare cluster creation script.
- [ ] Create Kind cluster.
- [ ] Verify node readiness.
- [ ] Verify system pods.
- [ ] Verify default StorageClass.

### 8. Result

**Status:** Completed  
**Completion date:** 2026-12-20

The local Kind cluster was successfully created and verified.

| Property | Result |
|---|---|
| Cluster name | lacdau |
| Kubernetes version | v1.37.0 |
| Kubernetes context | kind-lacdau |
| Container runtime | containerd 2.3.4 |
| Control-plane nodes | 1/1 Ready |
| Worker nodes | 2/2 Ready |
| System pods | 13/13 Running |
| Pod restarts | 0 |
| Default StorageClass | standard |
| Storage provisioner | rancher.io/local-path |

All Kubernetes nodes and system pods are healthy.

The default StorageClass is available for PostgreSQL persistent storage. No additional storage provisioner is required.

Local Kubernetes infrastructure is ready for application deployment.

### 9. Next Step

Phase 02.02 — PostgreSQL Deployment & Data Restoration.
