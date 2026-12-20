# Phase 02.06 — Ingress & Reverse Proxy

**Status:** Completed

## Implementation

- Started Cloud Provider Kind and verified its default IngressClass.
- Created a shared Ingress resource for Dashboard, Auth Server, and Backend.
- Configured host-based routing using the existing ClusterIP services.
- Deployed an external Nginx reverse proxy using Docker Compose.
- Created a dedicated Docker bridge network connecting Nginx and Envoy.
- Configured HTTP forwarding with the original Host header and forwarded headers.
- Restricted access to `/actuator` and `/internal` endpoints through Nginx.
- Added `scripts/start-proxy.sh` to automate Envoy discovery, network configuration, and proxy startup.
- Added `scripts/update-local-hosts.sh` to resolve the Homelab IPv4 address and update the laptop's hosts file.

## Routing Configuration

| Hostname | Target service |
|---|---|
| dashboard.lacdau.test | dashboard:80 |
| auth.lacdau.test | auth:80 |
| api.lacdau.test | backend:80 |

## Validation

- All three Ingress routes responded successfully.
- Dashboard returned HTTP 200 through Nginx.
- Auth Server JWKS endpoint returned HTTP 200.
- Backend categories endpoint returned HTTP 200.
- Restricted endpoints returned HTTP 404.
- Requests with unknown hostnames returned HTTP 404.
- Dashboard was accessible from the laptop using its local domain.

## Limitations

- Local traffic uses HTTP without TLS.
- Cloud Provider Kind must be started before deploying the proxy.
- The proxy startup script must be rerun if the Envoy container is recreated.
- Endpoint restrictions apply only to traffic passing through Nginx.
- Envoy's published host port may allow direct access that bypasses Nginx.
- Local hostname resolution depends on the availability of `homelab.local`.
- Chrome requires a secure-context override for OAuth2 PKCE in the local HTTP environment.