# Phase 06.03 — AWS Rollback Validation

**Date:** 2026-12-31  
**Status:** Completed  
**Environment:** AWS EKS

## 1. Objective

Validate the automatic rollback mechanism of the existing Jenkins CD pipeline when an application deployment fails.

Verify that Kubernetes preserves the existing healthy Backend Pod during the failed upgrade and that Helm restores the previous release configuration without manual intervention.

Monitor public API availability throughout the validation process.

## 2. Test Configuration

The Backend application was selected for rollback validation.

| Component | Configuration |
|---|---|
| EKS cluster | `do2606` |
| Namespace | `bdduong-ns` |
| Helm release | `backend` |
| Jenkins job | `lacdau-backend-cd` |
| Infrastructure revision | `98cd703` |
| Deployment strategy | RollingUpdate |
| maxSurge | 1 |
| maxUnavailable | 0 |
| Helm timeout | 5 minutes |
| Automatic rollback | Enabled through `--atomic` |

The existing CD pipeline and deployment script were reused without modification.

No application source code changes or additional CI builds were required.

## 3. Baseline Verification

Before triggering the failed deployment, the existing Backend release and application availability were verified.

| Attribute | Baseline |
|---|---|
| Helm revision | 1 |
| Helm status | deployed |
| Image tag | `lacdau-backend-ci-1-d546d5b` |
| Pod | `backend-6f64d76864-wv52j` |
| Pod IP | `172.31.4.183` |
| Available replicas | 1/1 |
| Container restarts | 0 |
| Public API response | HTTP 200 |

The following public endpoint was selected for availability monitoring:

```text
https://bdduong-lacdau-api.do2606.click/api/categories
```

## 4. Failure Simulation

A nonexistent ECR image tag was selected:

```text
lacdau-backend-ci-999999-deadbee
```

The tag followed the expected AWS image naming convention but did not reference an existing image.

Its absence was verified using the AWS CLI:

```bash
aws ecr describe-images \
    --region ap-southeast-1 \
    --repository-name do2606/bdduong \
    --image-ids imageTag=lacdau-backend-ci-999999-deadbee
```

The command returned `ImageNotFoundException`, confirming the intended failure condition.

## 5. Availability Monitoring

A temporary Bash monitoring script was executed on the Management EC2 instance before triggering the CD pipeline.

The script performed the following operations:

- Sent HTTP requests to the public Backend API.
- Polled Backend Pod readiness and container status.
- Recorded HTTP response codes and UTC timestamps.
- Displayed Pod and HTTP status changes.
- Counted successful and failed HTTP requests.
- Recorded the first HTTP failure, if any.
- Generated a summary when monitoring was stopped.

The polling loop used a two-second sleep interval between iterations.

Monitoring logs were stored at:

```text
/tmp/lacdau-rollback-20261231T150527Z/
```

The monitoring script did not modify Kubernetes resources.

## 6. Failed CD Execution

The Backend CD pipeline was triggered manually using the following parameters:

| Parameter | Value |
|---|---|
| Build number | 2 |
| ENVIRONMENT | `aws` |
| IMAGE_TAG | `lacdau-backend-ci-999999-deadbee` |

The pipeline successfully completed infrastructure repository checkout and deployment configuration validation.

The deployment agent executed:

```bash
./scripts/deploy-app.sh backend aws lacdau-backend-ci-999999-deadbee
```

Kubernetes created a new Backend Pod using the nonexistent image.

The new Pod failed to pull the image and alternated between `ErrImagePull` and `ImagePullBackOff`.

The existing Backend Pod remained Running and Ready during the observed upgrade process.

After the configured five-minute timeout, Helm reported:

```text
Error: UPGRADE FAILED: release backend failed, and has been rolled back due to atomic being set: context deadline exceeded
```

The Jenkins pipeline terminated with exit code 1 and the expected FAILURE result.

No manual rollback command was executed.

## 7. Rollback Timeline

All timestamps are recorded in UTC.

| Time | Event |
|---|---|
| 15:05:27 | Monitoring started; existing Backend Pod Ready; HTTP 200 |
| 15:06:22 | Helm upgrade initiated |
| 15:06:23 | New Pod observed in ErrImagePull state |
| 15:06:37 | New Pod observed in ImagePullBackOff state |
| 15:06–15:11 | Repeated image pull failures; existing Pod remained Ready |
| 15:11:22 | Automatic rollback completed; failed Pod no longer observed |

The Helm upgrade failed after approximately five minutes, consistent with the configured deployment timeout.

## 8. Availability Monitoring Results

| Metric | Result |
|---|---:|
| Total HTTP requests | 146 |
| Successful HTTP requests | 146 |
| Failed HTTP requests | 0 |
| HTTP 200 responses | 146 |
| Observed success rate | 100% |
| First HTTP failure | None |

No service interruption was observed at the sampled request times during the failed deployment and automatic rollback.

The original Backend Pod continued serving public API requests while the replacement Pod failed to become Ready.

## 9. Post-rollback Verification

### 9.1. Helm Release History

The Backend release history was inspected after the pipeline completed.

| Revision | Time (UTC) | Status | Description |
|---:|---|---|---|
| 1 | 14:54:16 | superseded | Install complete |
| 2 | 15:06:22 | failed | Upgrade failed: context deadline exceeded |
| 3 | 15:11:22 | deployed | Rollback to 1 |

Helm created revision 3 by restoring the configuration from revision 1.

### 9.2. Backend Deployment

| Attribute | Final state |
|---|---|
| Helm revision | 3 |
| Helm status | deployed |
| Image tag | `lacdau-backend-ci-1-d546d5b` |
| Pod | `backend-6f64d76864-wv52j` |
| Pod IP | `172.31.4.183` |
| Ready replicas | 1/1 |
| Available replicas | 1/1 |
| Container restarts | 0 |

The original image configuration was restored successfully.

The original Backend Pod remained available without recreation, and the failed replacement Pod was removed.

### 9.3. ALB Target Health

The Backend target group was inspected directly through the AWS ELBv2 API.

| Attribute | Result |
|---|---|
| Target IP | `172.31.4.183` |
| Target port | 8080 |
| Availability Zone | `ap-southeast-1c` |
| Target health | Healthy |

The original Backend Pod remained registered as a healthy ALB target after rollback.

### 9.4. Overall Workload Status

All application and database Pods remained operational after the rollback.

| Workload | Ready | Status | Restarts |
|---|---|---|---:|
| Auth Server | 1/1 | Running | 0 |
| Backend | 1/1 | Running | 0 |
| Dashboard | 1/1 | Running | 0 |
| PostgreSQL | 1/1 | Running | 0 |

## 10. Validation Summary

| Validation | Result |
|---|---|
| Baseline deployment verification | PASS |
| Nonexistent ECR image verification | PASS |
| Failed deployment simulation | PASS |
| Image pull failure observation | PASS |
| Existing Pod preservation | PASS |
| Expected Jenkins failure result | PASS |
| Helm automatic rollback | PASS |
| Original image restoration | PASS |
| Final Helm release status | PASS |
| Backend readiness | PASS |
| ALB target health | PASS |
| Public API availability monitoring | 146/146 PASS |
| Overall workload readiness | 4/4 PASS |

## 11. Scope and Limitations

- Rollback validation was limited to the Backend application.
- The simulated failure involved a nonexistent container image.
- HTTP availability was measured through periodic requests to a single public API endpoint.
- The actual sampling interval included HTTP request execution time, Kubernetes polling time, and the configured sleep interval.
- The observed 100% success rate does not establish a general zero-downtime guarantee.
- Database migration failures, application-level regressions, infrastructure failures, and disaster recovery scenarios were not tested.
- The validation did not include concurrent load testing.
- Monitoring logs were stored temporarily on the Management EC2 instance rather than in a centralized monitoring system.

## 12. Outcome

The existing Jenkins CD pipeline successfully triggered Helm automatic rollback following a failed Backend deployment.

Kubernetes preserved the original healthy Backend Pod, and Helm restored the previous release configuration without manual intervention.

All 146 sampled HTTP requests returned HTTP 200 during the validation period.

The final Backend release was deployed successfully, the ALB target remained healthy, and all application and database workloads were Running and Ready.

AWS CI/CD and automatic rollback validation were completed.