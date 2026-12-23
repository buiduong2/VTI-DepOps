# Phase 03.07 – Deployment Failure Handling and Rollback

## 1. Objective

Implement automatic recovery from failed Kubernetes deployments while preserving manual application rollback capabilities.

## 2. Implementation

Updated the shared deployment script:

`scripts/deploy-app.sh`

Added the `--atomic` option to the Helm upgrade command:

```bash
helm upgrade --install "$APP" \
  "$ROOT_DIR/charts/web-app" \
  --namespace "$NAMESPACE" \
  --values "$ROOT_DIR/values/$ENVIRONMENT/$APP.yaml" \
  --set-string "image.tag=$IMAGE_TAG" \
  --atomic \
  --wait \
  --timeout 5m
```

All three application CD pipelines inherit this behavior through the shared deployment script.

Implementation commit: `a1ea6a8`

## 3. Automatic Rollback Validation

### TC01 – Deployment with a Nonexistent Image

Test parameters:

| Parameter | Value |
|---|---|
| Application | backend |
| Environment | local |
| Image tag | nonexistent-rollback-test |
| Previous stable image | ci-3-862ee01 |
| Deployment timeout | 5 minutes |

### Observed Behavior

- Kubernetes created a new Pod using the invalid image tag.
- The new Pod entered `ErrImagePull` and `ImagePullBackOff`.
- The existing stable Pod remained running.
- Helm upgrade failed after the configured timeout.
- Helm automatically rolled back to the previous successful release.
- The failed Pod was removed.
- Jenkins reported the deployment as `FAILURE`.

### Helm Release History

| Revision | Status | Description |
|---|---|---|
| 3 | superseded | Previous successful deployment |
| 4 | failed | Upgrade failed: context deadline exceeded |
| 5 | deployed | Rollback to revision 3 |

### Final Verification

| Verification | Result |
|---|---|
| Deployment failure detection | Passed |
| Automatic Helm rollback | Passed |
| Previous image restoration | Passed |
| Kubernetes rollout verification | Passed |
| Stable Pod preservation | Passed |
| Jenkins failure reporting | Passed |

Restored image:

`duongbd1997/lacdau-backend:ci-3-862ee01`

The original Backend Pod remained in the `Running` state with `1/1` readiness and zero restarts.

## 4. Manual Rollback Strategy

Application rollback can be performed through the existing CD pipeline by selecting a previously published image tag.

When restoration of the previous Helm-managed manifests and release configuration is required, the Helm CLI can be used:

```bash
helm history backend -n lacdau

helm rollback backend <revision> \
  --namespace lacdau \
  --wait \
  --timeout 5m
```

A dedicated rollback pipeline was not implemented because the existing deployment pipeline already supports application image selection.

## 5. Limitations

- Automatic rollback was validated on the Backend application only.
- Manual rollback was not tested separately.
- Continuous application traffic was not monitored during the rollback test; zero downtime is therefore not verified.
- Automatic rollback only handles failures detected during the Helm upgrade operation.
- Secrets and ConfigMaps managed outside the Helm release are not automatically restored.
- Database rollback and migration compatibility are outside the current scope.
- Deployment configuration is not pinned to a specific infrastructure Git revision.

## 6. Outcome

Successfully implemented and validated automatic deployment rollback using Helm.

The local CI/CD system now supports:

- Independent CI and CD execution.
- Optional automatic deployment.
- CI quality gate protection.
- Automatic recovery from failed Helm upgrades.
- Manual application version selection.

Phase 03 – Local CI/CD Implementation is complete.