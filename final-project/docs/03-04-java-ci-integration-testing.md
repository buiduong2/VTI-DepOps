# Phase 03.04 — Java CI & Integration Testing

## Objective

Establish a reproducible Java build and integration testing workflow for the Auth Server and Backend before implementing their Jenkins CI pipelines.

## 1. Test Database Infrastructure

Created a dedicated PostgreSQL test environment using Docker Compose.

- Image: `postgres:17-alpine`
- Database: `lacdau_test`
- Local endpoint: `localhost:5435`
- Storage: temporary filesystem (`tmpfs`)
- Seed file: `database/seed/lacdau-seed.dump`
- Database schema validation enabled during integration testing.

The test database is isolated from the application runtime database.

## 2. Auth Server Test Stabilization

- Configured a dedicated test profile.
- Configured test-only OAuth2 clients and external service properties.
- Updated repository queries and test fixtures.
- Removed dependencies on unstable hardcoded test data where necessary.
- Corrected PostgreSQL query compatibility issues.
- Verified the application using Maven `clean verify`.

Result: **19 tests passed, 0 failures, 0 errors.**

Commit: `3c728a3`

## 3. Seed Database Repair

Identified missing and incorrect product associations in the original seed database.

### Product Detail

Restored missing associations between `product` and `product_detail` using the original seeding logic.

### Relate Info

Reconstructed product variant associations using the original scraped product data, product codes, relate groups, and variant names.

| Association | Repaired coverage |
|---|---:|
| Total products | 902 |
| Product details | 902 |
| Relate information | 749 |

Exported the repaired database and replaced the original seed dump.

Commit: `bd9bf3a`

## 4. Backend Test Stabilization

### Test Configuration

- Introduced reusable `@RepositoryTest` configuration.
- Updated `@ServiceTest` to reuse repository test infrastructure.
- Configured PostgreSQL datasource properties for integration testing.
- Corrected dependency injection for service-layer test configurations.

### Repository and Specification Tests

- Updated outdated JPQL queries and DTO projections.
- Corrected product and customer filtering logic.
- Updated test fixtures to match the seed dataset.
- Removed unnecessary assumptions about query result ordering.

### Service Tests

- Corrected mapper dependency injection.
- Updated product DTO validation fixtures.
- Updated product deletion tests to respect foreign key constraints.

### Controller and Security Tests

- Updated mocked controller dependencies.
- Migrated product update tests to multipart requests.
- Restored DTO validation for the product update endpoint.
- Reused the existing security context factory.
- Added configurable user IDs to mock authentication tokens.
- Updated employee registration endpoint tests.

Commit: `ec6a4a1`

## 5. Local Build Verification

Executed:

```bash
./mvnw clean verify
```

| Application | Tests | Failures | Errors | Result |
|---|---:|---:|---:|---|
| Auth Server | 19 | 0 | 0 | SUCCESS |
| Backend | 82 | 0 | 0 | SUCCESS |
| Total | 101 | 0 | 0 | SUCCESS |

Verified Backend artifact:

```text
target/backend-0.0.1-SNAPSHOT.jar
Size: 69 MB
```

## 6. Known Limitations

- Two Backend controller tests remain empty placeholders.
- Some potential application-level defects were identified but deferred.
- The repaired seed dump has not been applied to the existing Kubernetes database.
- Jenkins-based integration testing has not yet been implemented.
- Clean database restoration and association counts still require explicit verification.

## 7. Next Steps

- [ ] Push application repository commits.
- [ ] Design an ephemeral PostgreSQL environment for each Jenkins build.
- [ ] Configure isolated Docker networking between the Java agent and PostgreSQL.
- [ ] Restore the seed database automatically.
- [ ] Implement the Auth Server CI pipeline.
- [ ] Implement the Backend CI pipeline.
- [ ] Publish JUnit test reports.
- [ ] Archive JAR artifacts.
- [ ] Build and push Docker images.
- [ ] Verify automatic cleanup after successful and failed builds.

## Status

**In progress — Local Java build and test baseline completed. Jenkins CI implementation pending.**
