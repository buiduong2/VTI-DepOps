# Phase 02.03 — Auth Server Deployment

**Date:** 2026-12-20  
**Environment:** Local Kind Cluster  
**Status:** Completed

## 1. Implementation

- Extended the shared `web-app` Helm chart to support configurable deployment strategies.
- Reused the Auth Server image from Phase 01 as the initial deployment baseline.
- Published the image to Docker Hub.
- Configured application environment variables for Kubernetes.
- Extended the Secret management script.
- Created a reusable application deployment script.
- Deployed Auth Server using Helm.

## 2. Deployment Configuration

| Property | Value |
|---|---|
| Namespace | lacdau |
| Helm release | auth |
| Image | duongbd1997/lacdau-auth:kind-v1 |
| Replicas | 1 |
| Deployment strategy | Recreate |
| Spring profile | PROD |
| Service type | ClusterIP |
| Service port | 80 |
| Container port | 8080 |
| Database | postgres:5432/lacdau |
| Secret | auth-secret |
| CPU request / limit | 100m / 1000m |
| Memory request / limit | 512Mi / 1Gi |
| Ingress | Disabled |
| Autoscaling | Disabled |

## 3. Implementation Files

- `charts/web-app/values.yaml`
- `charts/web-app/templates/deployment.yaml`
- `envs/local/auth.env.example`
- `envs/local/auth.env` — excluded from Git
- `values/local/auth.yaml`
- `scripts/apply-secrets.sh`
- `scripts/deploy-app.sh`

## 4. Deployment Commands

```bash
./scripts/apply-secrets.sh
./scripts/deploy-app.sh auth
```

## 5. Validation Results

| Check | Result |
|---|---|
| Helm deployment | Successful |
| Image pull from Docker Hub | Successful (16.2s) |
| Deployment duration | Approximately 52s |
| Pod readiness | 1/1 |
| Container restarts | 0 |
| PostgreSQL connection | Successful |
| Overall health | HTTP 200 — UP |
| Liveness probe | HTTP 200 — UP |
| Readiness probe | HTTP 200 — UP |
| JWKS endpoint | RSA public key returned |

The application successfully started using the PROD profile and connected to PostgreSQL 18.7.

Startup probe failures occurred during application initialization and recovered without container restarts.

## 6. Internal Endpoints

```text
http://auth
http://auth/oauth2/jwks
http://auth/actuator/health
http://auth/actuator/health/liveness
http://auth/actuator/health/readiness
```

## 7. Limitations and Deferred Work

- The baseline image is not linked to a verified Git commit.
- Legacy hardcoded credentials remain in the packaged DEV configuration. GitHub and Google credentials were revoked; configuration cleanup and image rebuilding are deferred to Phase 03.
- Auth Server runs with a single replica and in-memory sessions.
- RSA signing keys are regenerated on application restart.
- Social login and email functionality are outside the project scope.
- Ingress and external access are deferred to Phase 02.06.
- End-to-end OAuth2 authentication and JWT validation are deferred to Phase 02.07.