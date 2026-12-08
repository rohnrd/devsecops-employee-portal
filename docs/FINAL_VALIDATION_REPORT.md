# Final validation report — actual evidence

Date: 2026-12-09, Asia/Kolkata. Development host: macOS ARM64, 8 detected CPUs. Host memory query was restricted; Ubuntu resource scripts read total and available memory before cluster creation. Initial free disk approximately 6.1 GiB; approximately 4 GiB after isolated tools. No infrastructure was applied, no privileged installer executed, no GitHub code pushed and no repository settings changed.

## Readiness assessment

Source implementation and the checks below are ready for review. **The complete end-to-end platform is not validated or release-approved.** A running Docker/Ubuntu lab, manual credential/repository setup and successful strict security/runtime/recovery checks are still required. IMPLEMENTATION_STATUS.md records each component separately.

## Build and application evidence

- Downloaded isolated Temurin 21.0.8+9 and Maven 3.9.11 under ignored .local; verified official SHA256/SHA512 checksums. No system Java installation changed.
- Final Maven `verify` with `-Dtest=EmployeeServiceTest,EmployeeControllerTest` passed: **15 tests, 0 failures, 0 errors, 0 skipped** (7 service, 8 controller). It compiled application and integration-test sources and produced backend/target/employee-portal.jar.
- JaCoCo reports 29 covered / 36 total executable lines (80.6%), 8 covered / 16 branches (50%) for the executed suite. This is not a real-database integration coverage claim. Coverage artifact: backend/target/site/jacoco/index.html and jacoco.xml.
- Zip inspection confirmed BOOT-INF/classes/static/index.html, js/app.js, css/app.css and assets/bootstrap.min.css. Bootstrap 5.3.8 CSS passed pinned official SHA384 verification.
- Browser fixture smoke test passed: fixture loading, safe literal rendering of hostile HTML-like text, add-form submission, dialog closure, mobile document width and absence of page errors. Desktop/mobile screenshots in reports/ were inspected. API responses were explicitly mocked, including the health indicator; these are not live system measurements.
- Real PostgreSQL integration attempt reached Testcontainers Docker discovery but no database started; bounded wrapper stopped it at 60 seconds. **NOT RUN: migrations against real PostgreSQL, real CRUD, persistent restart and live Swagger.** Compose configuration validation passed, but Compose startup/image health/non-root tests are NOT RUN because Docker daemon requests stalled.

Exact local build used for the verified suite (standard environment):

```bash
mvn -B -f backend/pom.xml -Dtest=EmployeeServiceTest,EmployeeControllerTest verify
```

Do not use selective tests as a substitute for full CI. `make test` runs all tests, including the Docker-dependent suite.

## Configuration and platform evidence

- `make audit` passed XML/JSON contracts, frontend DOM references, no innerHTML rendering, dashboard parity, Makefile script references, JS syntax and Bash syntax.
- All non-template source YAML parses; 13 JSON documents parse. Python integration/smoke sources compile. No claim of complete GitHub Actions semantic execution is implied by YAML parsing.
- Helm lint passed; full and isolated application manifests render. Default deployment fails closed without approved digest. Offline rendering used an explicit fixture digest or a test-only requireDigest override; no fixture digest is a deployment artifact.
- kubeconform 0.7.0 against Kubernetes 1.33.0: **10 core resources valid, 0 invalid, 0 errors, 0 skipped**. This excludes custom resources. Required CRD/server-side dry-run checks are NOT RUN.
- Terraform initialization downloaded exact Kubernetes 2.38.0 and Helm 2.17.0 providers, verified their upstream signatures and generated infra/terraform/.terraform.lock.hcl. `terraform fmt -check -recursive` and `terraform validate` passed. Validation required execution outside sandbox provider-startup restrictions. No Terraform plan/apply was executed.
- Argo CD 8.3.0, Vault 0.30.1, VSO 0.10.0 and kube-prometheus-stack 77.5.0 downloaded/rendered with supplied values. Confirmed service names used in access instructions, VSO deployment name and Grafana datasource uid prometheus. Corrected ignored ApplicationSet enabled flag to replicas=0.
- Vault telemetry listener configuration matches the pinned chart documentation. Terraform enables the chart-provided Vault ServiceMonitor only after monitoring CRDs exist, avoiding duplicate resource ownership.
- All **14 Mermaid diagrams syntax-rendered successfully into SVG** using Mermaid CLI 11.12.0 and installed Chrome.
- `promtool check rules monitoring/alerts/portal-rules.yaml` passed: **11 rules found**. Actual scraping, rules loading, six dashboard provisioning and alert firing are NOT RUN; scripts/verify-monitoring.sh performs live full-profile checks when available.

## Security evidence and limits

- Trivy 0.76.2 binary downloaded and SHA256-verified. Source secret scan completed with no HIGH/CRITICAL findings. Intentional exclusions: generated .env, local caches/tools, reports, Git metadata and build output. It warned that inherited POM versions were not resolved; this secret-only result is not dependency vulnerability analysis.
- Rendered Kubernetes configuration scan completed using embedded checks: **24 successful checks, 0 HIGH/CRITICAL failures**. Online check-bundle retrieval stalled; the embedded-check fallback is explicitly recorded and not substituted for the strict release workflow. Raw Helm template scans produced parsing/coverage warnings, so automation was corrected to scan rendered manifests separately from source.
- JAR dependency vulnerability scan attempted public vulnerability DB retrieval but stalled and was interrupted. No completed dependency report exists. Image scanning, Sonar quality gate and ZAP are **NOT RUN**. No vulnerability-free, quality-gate-approved or exhaustive security claim is made.
- Actual local source/config reports: reports/trivy-secrets.json and reports/trivy-rendered.json. Earlier exploratory reports are retained locally but their incomplete/raw-template coverage must not be used as release evidence.
- CI is configured to fail closed on scanner errors and disallowed findings. No live GitHub Actions run, GHCR publication, GitOps promotion, Argo reconciliation or branch protection validation occurred.

## Cross-component audit

| Contract | Actual check / outcome |
|---|---|
| UI/API paths and pagination | MockMvc plus frontend fixtures cover stable content/totalElements/totalPages response contract |
| Frontend packaging and Docker artifact | JAR inspection passed; Dockerfile references target/employee-portal.jar |
| Schema/entity mapping | Names/types reviewed and both compile; real Flyway/Hibernate validation NOT RUN |
| Compose/Spring environment | DB_HOST/PORT/NAME/USER/PASSWORD consistent; no password defaults; config parses |
| GHCR/GitOps image | Same repository as detected remote; digest promotion script validates SHA256; initial digest intentionally blank |
| Argo chart/values paths | Existing helm/portal-chart and ../../gitops/application-values.yaml confirmed |
| Workload Services/probes/Ingress | Selectors and named ports match rendered workload schemas; optional Ingress points to employee-portal:8080 |
| Vault credentials | KV secret/db-credentials, role portal-role, portal-sa and destination db-credentials keys username/password match consumers |
| Monitoring | Correct http/metrics named ports; release monitoring selectors; datasource uid prometheus; histograms enabled |
| Persistence | Retained PVC annotations, separate backup and isolated restore; no live restart/recovery claim |
| DAST target | Fixed Compose network and authorized portal service; active API scan separately gated |
| Docs/scripts | Existing targets and scripts audited; runtime access service names checked against platform renders |

## Required next steps

1. Prepare approved Ubuntu 24.04 VM with sufficient RAM/disk; review prerequisite installer and pin support/security status.
2. Run make configure, make local-up, make test and make e2e on a working Docker host. Confirm persistent data survives controlled restart.
3. Follow RUN_APPLICATION.md chapter 6 for reviewed Terraform plan/apply, secure Vault initialization/unseal/auth and full-profile monitoring.
4. Configure GitHub variables/security token/trusted runner, read-only repository and package pulls where private. Run all strict gates before any approved image publication. Review/merge the digest PR.
5. Verify Synced/Healthy, VSO synchronization, UID 10001, PVC Bound, actual targets/rules/dashboards, authorized DAST, drift, backup/isolated restore and known-good rollback.
6. Record fresh actual results here. Do not mark end-to-end completion until those mandatory checks pass.

## Evidence locations

Ignored local logs: .local/final-tests.log, .local/integration-tests.log, .local/trivy-*.log. Test XML and coverage: backend/target/. Screenshots and source/config scan JSON: reports/. Editable/rendered diagrams: docs/diagrams/. Full source tree: docs/REPOSITORY_TREE.md. Version/support references: docs/VERSION_MATRIX.md. All eight original PNG contents are preserved under [docs/comics](comics/README.md), with numbered filenames for the reading order.
