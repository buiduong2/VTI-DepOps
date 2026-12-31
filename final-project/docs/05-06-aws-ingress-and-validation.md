# Phase 05.06 — AWS Ingress and Application Validation

**Date:** 2026-12-31  
**Status:** Completed  
**Environment:** AWS EKS

## 1. Objective

Expose the deployed Lacdau applications through the existing shared AWS Application Load Balancer.

Validate public HTTPS routing, ALB target health, internal endpoint protection, and end-to-end application functionality.

## 2. Ingress Configuration

The AWS Ingress manifest was maintained independently of the application Helm releases.

**Manifest:** `networking/aws/ingress.yaml`

| Attribute | Value |
|---|---|
| Ingress name | `lacdau` |
| Namespace | `bdduong-ns` |
| Ingress class | `alb` |
| Ingress group | `alb-do2606-group` |
| Target type | `ip` |
| Listener ports | HTTP 80, HTTPS 443 |

The configuration reused the existing shared ALB and Route 53 records provisioned in Phase 05.03.

No dedicated ALB or additional TLS certificate was provisioned.

### 2.1. Public Routing

| Host | Path | Kubernetes Service |
|---|---|---|
| `bdduong-lacdau-dashboard.do2606.click` | `/` | `dashboard:80` |
| `bdduong-lacdau-auth.do2606.click` | `/` | `auth:80` |
| `bdduong-lacdau-api.do2606.click` | `/` | `backend:80` |

### 2.2. Internal Endpoint Protection

The Ingress configuration was updated to block public access to internal and management endpoints on the Auth Server and Backend.

**Infrastructure commit:** `6621b8b`

The following path prefixes were blocked:

- `/actuator`
- `/internal`

An ALB custom action was configured to return HTTP 404 directly:

```yaml
alb.ingress.kubernetes.io/actions.block-internal: >
  {"type":"fixed-response","fixedResponseConfig":{"contentType":"text/plain","statusCode":"404","messageBody":"Not Found"}}
```

The blocked paths referenced the `block-internal` action using the `use-annotation` service port.

No additional Kubernetes Service was required for this action.

The Dashboard retained its existing public routing configuration.

## 3. Ingress Deployment

The AWS Load Balancer Controller was verified to be available before deployment.

A server-side dry run completed successfully:

```bash
kubectl apply --dry-run=server -f networking/aws/ingress.yaml
```

The Ingress was then deployed:

```bash
kubectl apply -f networking/aws/ingress.yaml
```

The AWS Load Balancer Controller successfully reconciled the Ingress in approximately eight seconds.

The assigned address matched the existing shared ALB:

```text
k8s-albdo2606group-4aa6ba33ce-1096545097.ap-southeast-1.elb.amazonaws.com
```

Three TargetGroupBinding resources were created for the application Services.

## 4. ALB Target Health Validation

Target health was verified directly through the AWS ELBv2 API.

| Application | Target IP | Target Port | Health |
|---|---|---:|---|
| Auth Server | `172.31.14.62` | 8080 | Healthy |
| Backend | `172.31.4.183` | 8080 | Healthy |
| Dashboard | `172.31.8.12` | 80 | Healthy |

All three application targets were registered successfully in IP target mode.

The internal endpoint protection rules did not prevent ALB health checks from reaching the application targets.

## 5. Public HTTPS Validation

Public endpoints were tested using curl without disabling TLS certificate verification.

| Application | Endpoint | Expected | Actual |
|---|---|---:|---:|
| Dashboard | `/` | 200 | 200 |
| Auth Server | `/oauth2/jwks` | 200 | 200 |
| Backend | `/api/categories` | 200 | 200 |

All three public endpoints returned HTTP 200 without TLS verification errors.

The results confirmed successful DNS resolution, HTTPS connectivity, and application routing through the shared ALB.

## 6. Internal Endpoint Protection Validation

The following paths were tested against both the Auth Server and Backend public domains.

| Path | Auth Server | Backend |
|---|---:|---:|
| `/actuator` | 404 | 404 |
| `/actuator/health` | 404 | 404 |
| `/actuator/health/readiness` | 404 | 404 |
| `/internal` | 404 | 404 |
| `/internal/health` | 404 | 404 |

All ten requests returned the expected HTTP 404 status.

Public application endpoints remained accessible, and all three ALB targets remained healthy.

## 7. End-to-end Application Validation

A manual functional smoke test was performed through the public Dashboard URL:

```text
https://bdduong-lacdau-dashboard.do2606.click
```

| Test | Result |
|---|---|
| Dashboard loading | PASS |
| HTTPS redirect to Auth Server | PASS |
| Administrator authentication | PASS |
| OAuth callback to Dashboard | PASS |
| Product data retrieval | PASS |
| Order data retrieval | PASS |
| Logout | PASS |

The application successfully completed the authentication flow and retrieved application data through the deployed Backend.

The restored PostgreSQL database supported the tested application functionality.

No SSH tunnel or Kubernetes port forwarding was required to access the public application.

## 8. Final Workload Status

Following Ingress deployment, all Kubernetes workloads remained operational.

| Workload | Ready | Status | Restarts |
|---|---|---|---:|
| Auth Server | 1/1 | Running | 0 |
| Backend | 1/1 | Running | 0 |
| Dashboard | 1/1 | Running | 0 |
| PostgreSQL | 1/1 | Running | 0 |

## 9. Validation Summary

| Validation | Result |
|---|---|
| Server-side Ingress validation | PASS |
| Ingress deployment | PASS |
| ALB reconciliation | PASS |
| Existing shared ALB reuse | PASS |
| TargetGroupBinding creation | 3/3 PASS |
| ALB target health | 3/3 Healthy |
| Public HTTPS endpoints | 3/3 PASS |
| Internal endpoint protection | 10/10 PASS |
| Functional smoke tests | 7/7 PASS |
| Kubernetes workload readiness | 4/4 PASS |

## 10. Scope and Limitations

- The deployment reused an existing shared ALB, hosted zone, and TLS configuration.
- Internal endpoint protection was validated using standard request paths on the Auth Server and Backend domains.
- The security validation was not a comprehensive penetration test.
- HTTP-to-HTTPS listener redirection was not independently retested during this phase.
- Existing unrelated applications sharing the ALB were not independently regression-tested.
- Functional validation was limited to the primary authentication and data retrieval flows.
- Load testing, high availability, and disaster recovery were outside the scope of this phase.

## 11. Outcome

The Lacdau applications were successfully exposed through the existing shared AWS ALB using three public HTTPS domains.

Public application routing, ALB target health, internal endpoint protection, and the primary end-to-end application flows were successfully validated.

The AWS application deployment phase was completed.