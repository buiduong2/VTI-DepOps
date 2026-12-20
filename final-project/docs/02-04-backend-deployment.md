# Phase 02.04 — Backend Deployment

**Date:** 2026-12-20  
**Environment:** Local Kind Cluster  
**Status:** Completed

## 1. Implementation

- Reused the Backend image from Phase 01.
- Published the baseline image to Docker Hub.
- Configured Backend environment variables for Kubernetes.
- Rotated Cloudinary credentials and updated the runtime configuration.
- Configured internal PostgreSQL and Auth Server endpoints.
- Extended the Secret management script.
- Reused the shared `web-app` Helm chart and application deployment script.
- Deployed Backend using the RollingUpdate strategy.

## 2. Deployment Configuration

| Property | Value |
|---|---|
| Namespace | lacdau |
| Helm release | backend |
| Image | duongbd1997/lacdau-backend:kind-v1 |
| Replicas | 1 |
| Deployment strategy | RollingUpdate |
| Max surge | 1 |
| Max unavailable | 0 |
| Spring profile | PROD |
| Service type | ClusterIP |
| Service port | 80 |
| Container port | 8080 |
| Database | postgres:5432/lacdau |
| JWKS URI | http://auth/oauth2/jwks |
| Secret | backend-secret |
| CPU request / limit | 100m / 1000m |
| Memory request / limit | 512Mi / 1Gi |
| Ingress | Disabled |
| Autoscaling | Disabled |

## 3. Implementation Files

- `envs/local/backend.env.example`
- `envs/local/backend.env` — excluded from Git
- `values/local/backend.yaml`
- `scripts/apply-secrets.sh`

Reused components:

- `charts/web-app/`
- `scripts/deploy-app.sh`

## 4. Deployment Commands

```bash
./scripts/apply-secrets.sh
./scripts/deploy-app.sh backend
```

## 5. Validation Results

| Check | Result |
|---|---|
| Deployment | Successful |
| Pod readiness | 1/1 |
| Container restarts | 0 |
| Spring Boot startup | 26.872 seconds |
| PostgreSQL connection | Successful |
| Hibernate schema validation | Successful |
| Overall health | HTTP 200 — UP |
| Liveness | HTTP 200 — UP |
| Readiness | HTTP 200 — UP |
| Internal DNS resolution | Successful |
| Cross-node communication | Successful |
| Auth JWKS endpoint | RSA public key returned |
| GET /api/categories | Category data returned |

Backend successfully communicated with PostgreSQL and Auth Server using Kubernetes internal services.

Backend and Auth Server were scheduled on separate worker nodes, validating cross-node communication.

## 6. Limitations and Deferred Work

- The baseline image is not linked to a verified Git commit.
- Legacy credential cleanup and reproducible image builds are deferred to Phase 03.
- RollingUpdate behavior and horizontal scaling have not been tested.
- Resource requests and limits have not been optimized.
- Cloudinary upload and deletion have not been tested.
- Registry pull events have not been independently verified.
- Protected API access and JWT validation are deferred to integration testing.
- External access is deferred to Phase 02.06.