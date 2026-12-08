# Implementation status

Updated 2026-12-09, Asia/Kolkata. VALIDATED applies only to the named check, not to an entire runtime subsystem. No full end-to-end success is claimed.

| Component | Files | Dependencies | Status | Build/check status | Actual validation result | Configuration, limitation and next action |
|---|---|---|---|---|---|---|
| Java source and JAR | backend/ | Java 21/Maven | VALIDATED | VALIDATED | Maven verify with selected unit/controller suites: BUILD SUCCESS; 13 application sources, 3 test sources compile | Real DB runtime pending; run make test on Docker host |
| Employee service tests | EmployeeServiceTest.java | JUnit/Mockito | VALIDATED | VALIDATED | 7 tests, zero failures/errors/skips | Database grouping/search behavior still needs PostgreSQL integration |
| HTTP controller tests | EmployeeControllerTest.java | MockMvc/Mockito | VALIDATED | VALIDATED | 8 tests, zero failures/errors/skips; actual MVC validation and headers | Service/database mocked in this suite |
| PostgreSQL integration | PortalIntegrationTest.java | Docker/Testcontainers | NOT RUN | VALIDATED | Attempt blocked during Docker discovery; stopped after 60 seconds before DB started | Run make test; no migration/real CRUD pass claimed |
| Frontend/JAR assets | frontend/, backend/pom.xml | Maven, local Bootstrap | VALIDATED | VALIDATED | Executable JAR contains HTML, JS, app CSS and Bootstrap CSS | No runtime CDN dependency; no real API/browser integration pass yet |
| Browser frontend | tests/smoke/browser.py | Playwright 1.57/Chrome | VALIDATED | VALIDATED | Fixture load/add form/XSS-safe text/dialog/mobile checks passed; screenshots inspected | APIs mocked; live database CRUD NOT RUN |
| Compose and Docker image | docker-compose.yml, docker/Dockerfile | Docker Engine | IMPLEMENTED | NOT RUN | Compose configuration validates; daemon connection hung | Start Docker on suitable host; make local-up; verify UID/health |
| Helm chart | helm/portal-chart/ | Helm/CRDs | VALIDATED | VALIDATED | Lint/render pass; kubeconform core workload schema 10 valid, 0 invalid/errors/skips | CRD schema and server dry-run NOT RUN; approved digest required |
| Terraform platform | infra/terraform/ | Providers/Kubernetes | VALIDATED | VALIDATED | init, fmt and validate pass; .terraform.lock.hcl generated | No infrastructure plan/apply performed; Ubuntu required |
| Platform chart pins | infra/terraform/values/ | Chart repositories | VALIDATED | VALIDATED | All four pinned charts downloaded/rendered; service names and datasource UID checked | Install/readiness NOT RUN; full profile needs Grafana Secret |
| Vault and VSO | vault/, chart/templates/vault.yaml | Persistent Vault/Kubernetes auth | IMPLEMENTED | NOT RUN | YAML/shell reviewed; no live Vault or VSO execution | Initialize/unseal securely; verify credential synchronization |
| GitHub CI and registry | .github/workflows/ci.yml | Repository setup/trusted runner | REQUIRES USER CONFIGURATION | NOT RUN | YAML parsed and immutable Action commits resolved officially | Configure SONAR_TOKEN, SONAR_HOST_URL, SECURITY_MODE and runner; no push/publication |
| GitOps deployment | gitops/ | Approved GHCR digest/Argo | REQUIRES USER CONFIGURATION | NOT RUN | Repository URL/path/values guards checked; initial digest blank intentionally | Publish approved image, review promotion PR and configure private access |
| Monitoring/alerts | monitoring/, chart dashboards | Full profile/metric sources | IMPLEMENTED | VALIDATED | 11 PromQL rules pass promtool; six dashboards parse and match packaged copies | Actual targets, loaded rules, dashboards/data and notifications NOT RUN |
| Source secret scan | reports/trivy-secrets.json | Trivy 0.76.2 | VALIDATED | VALIDATED | No HIGH/CRITICAL secret findings in scanned repository source | Generated local credentials/build/cache excluded; not complete security assurance |
| Rendered configuration scan | reports/trivy-rendered.json | Trivy embedded checks | VALIDATED | VALIDATED | 24 checks succeeded, 0 HIGH/CRITICAL failures | Online check bundle unavailable; embedded checks only |
| Dependency vulnerability scan | scripts/run-trivy.sh | Vulnerability DB download | NOT RUN | NOT RUN | JAR scan attempted; DB fetch stalled and was interrupted; no completed result | Run current DB-backed strict scans; no vulnerability-free claim |
| Container/Sonar/ZAP | security/, scripts/run-* | Docker/Sonar/scanner DB | NOT RUN | NOT RUN | No image/Sonar/ZAP reports generated | Run strict gates and authorized DAST on the configured lab |
| Recovery and drift | scripts/backup-*,restore-*,test-* | Running cluster/approved tests | IMPLEMENTED | NOT RUN | Shell/Python syntax validated; guarded scripts created | Persistence, backup/isolated restore, drift and known-good rollback NOT RUN |
| Ubuntu prerequisite installer | scripts/setup-prereqs.sh | Ubuntu/sudo/approved installation | IMPLEMENTED | NOT RUN | Shell syntax passes; checksums and Docker signing fingerprint guarded | Not run on Mac; requires APPROVE=install |
| Documentation and diagrams | RUN_APPLICATION.md, docs/ | Source contract audit | VALIDATED | VALIDATED | Execution manual, runbooks, mapping, 14 Mermaid sources and 14 rendered SVGs | Use actual results report; screenshots are fixture-only |

## Unresolved integration issues

- Current development host is macOS ARM64, not the Ubuntu 24.04 target; about 4 GiB free disk remains after isolated QA tools. Full-platform deployment is not feasible here.
- Docker daemon access stalled even outside sandbox restrictions. Real PostgreSQL/Testcontainers, Compose startup and image tests have no successful execution evidence.
- No Kubernetes cluster/platform controllers were installed. Vault setup, secrets synchronization, persistence and metrics must be proved on the approved lab.
- Initial approved GHCR digest, repository/package credentials and trusted main-only runner configuration are required. No remote push or settings change was performed.
- The requested maintained free Spring Boot 3.x baseline conflicts with 3.5.16 being the final OSS 3.5 release. ADR 001 records the support conflict; a supported 4.x migration remains a separate compatibility decision.
- Vulnerability DB retrieval stalled; strict dependency/image/Sonar/ZAP gates remain unverified and must not be bypassed. Historical pins require current security/support review.
