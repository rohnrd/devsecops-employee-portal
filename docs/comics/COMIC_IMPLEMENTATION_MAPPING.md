# Comic implementation mapping

Read the [numbered comic guide](README.md) first: **00** is the overview, followed by **01–07** for Parts A–G. Original supplied PNG contents are preserved in this folder; only names and location changed. The supplied architecture, roadmap, source, infrastructure, CI/CD, monitoring and validation references have been inspected; the editable Mermaid diagrams reflect the implementation.

Seven chapters: A blueprint (ARCHITECTURE.md); B roadmap (RUN_APPLICATION.md); C source (backend/frontend/database); D infrastructure (infra/terraform); E factory and delivery (.github/workflows and gitops); F monitoring/security (monitoring/security/vault); G validate and recover (tests/scripts and FINAL_VALIDATION_REPORT.md).

| Character / technology | Responsibility | Implementation | Verify |
|---|---|---|---|
|Ubuntu|operating environment|scripts/check-prereqs.sh|`make check`|
|Minikube|cluster manager|scripts/start-minikube.sh|`kubectl get nodes`|
|GitHub|source library|gitops/argo-application.yaml|`git remote -v`|
|GitHub Actions|production factory|.github/workflows/ci.yml|`gh run list`|
|Maven|application chef|backend/pom.xml|`make test`|
|JUnit|application tester|backend/src/test|`make test`|
|SonarQube|quality inspector|docker-compose.yml|`scripts/run-sonar.sh`|
|Docker|packaging specialist|docker/Dockerfile|`docker compose ps`|
|Trivy|security checkpoint|scripts/run-trivy.sh|`scripts/run-trivy.sh IMAGE`|
|GHCR|container warehouse|.github/workflows/ci.yml|`docker manifest inspect IMAGE`|
|Terraform|construction engineer|infra/terraform|`make terraform`|
|Helm|blueprint specialist|helm/portal-chart|`make helm`|
|Argo CD|delivery and repair|gitops/argo-application.yaml|`kubectl -n argocd get application employee-portal`|
|Vault|secret agent|vault/portal-policy.hcl|`scripts/verify-vault.sh`|
|VSO|credential courier|helm/portal-chart/templates/vault.yaml|`kubectl -n portal get vaultstaticsecret`|
|Spring Boot|portal superhero|backend/src/main/java/com/devsecops/portal|`scripts/verify-health.sh`|
|Controller|API traffic officer|backend/src/main/java/com/devsecops/portal/EmployeeController.java|`make e2e`|
|DTO|data gatekeeper|backend/src/main/java/com/devsecops/portal/EmployeeDTO.java|`make test`|
|Service|business manager|backend/src/main/java/com/devsecops/portal/EmployeeService.java|`make test`|
|Repository|data librarian|backend/src/main/java/com/devsecops/portal/EmployeeRepository.java|`make test`|
|PostgreSQL|record keeper|helm/portal-chart/templates/postgresql.yaml|`kubectl -n portal get statefulset`|
|Prometheus|health detective|helm/portal-chart/templates/monitoring.yaml|`make dashboards`|
|Grafana|dashboard analyst|monitoring/dashboards|`make dashboards`|
|Alertmanager|emergency dispatcher|monitoring/alertmanager.yaml|`make dashboards`|
|OWASP ZAP|authorized ethical tester|scripts/run-dast-scan.sh|`scripts/run-dast-scan.sh baseline`|
|DevSec-Bot|validation assistant|tests/e2e/lifecycle.py|`make e2e`|

Runtime/dependencies: Ubuntu hosts Docker and Minikube; Maven/JUnit run in build containers or CI; Sonar runs in Compose; Trivy/ZAP run on the VM/CI; Argo/Vault/VSO/monitoring run in their named namespaces; Java layers and frontend run in the application container; PostgreSQL runs in portal. Start applications with make local-up, platform with the chapter 6 sequence, and CI by an authorized main push. Common failures follow each dependent layer: missing binary/network, unavailable runtime, wrong credentials, invalid image/CRDs, resource pressure, missing metrics. See TROUBLESHOOTING.md for technology-specific diagnostics, interpretation and verification.

## Seven-chapter technical storyboard

### 01 · Part A — Architecture blueprint

[Open comic 01](01-part-a-architecture-blueprint.png)

The city team follows one request from browser to persistent storage. Terraform owns controllers and Argo owns application workloads.

Locate: docs/ARCHITECTURE.md and diagrams/01-overall-architecture.mmd. Demonstrate: Review network/ownership boundaries; no public access.

### 02 · Part B — Implementation roadmap

[Open comic 02](02-part-b-implementation-roadmap.png)

The landlord measures the VM before the manager allocates the cluster. Heavy inspectors take turns.

Locate: RUN_APPLICATION.md and scripts/check-prereqs.sh. Demonstrate: make check; full deployment requires Ubuntu and reviewed plans.

### 03 · Part C — Code to components

[Open comic 03](03-part-c-application-components.png)

The API officer accepts JSON, the DTO rejects invalid inputs, the service enforces uniqueness, and the librarian persists through JPA.

Locate: backend/, frontend/, Flyway migrations. Demonstrate: make test and make e2e; database tests require a real runtime.

### 04 · Part D — Terraform platform bootstrap

[Open comic 04](04-part-d-terraform-platform-bootstrap.png)

The construction engineer installs namespaces and pinned controller charts, then hands workload ownership to Argo. Vault waits for an authorized unseal ceremony.

Locate: infra/terraform/ and scripts/bootstrap-infra.sh. Demonstrate: make infra-plan then explicitly approved make infra-apply.

### 05 · Part E — CI/CD and GitOps

[Open comic 05](05-part-e-ci-cd-and-gitops.png)

The factory tests and scans, the guard blocks failures, the warehouse stores an approved image, and a reviewed digest PR instructs delivery.

Locate:  .github/workflows/ci.yml and gitops/. Demonstrate: Actual workflow artifacts and Synced/Healthy status; no remote execution claimed here.

### 06 · Part F — Monitoring and security

[Open comic 06](06-part-f-monitoring-and-security.png)

The detective scrapes true metric endpoints, the analyst displays collected series, and the dispatcher lists local alerts. The ethical tester scans only the authorized lab.

Locate: monitoring/, security/, scripts/run-dast-scan.sh. Demonstrate: promtool validates syntax; real target UP and DAST reports remain separate.

### 07 · Part G — Validate, heal, demonstrate

[Open comic 07](07-part-g-validation-and-recovery.png)

DevSec-Bot performs CRUD cleanup, checks UID and persistence, tests deliberate drift, and rehearses isolated recovery.

Locate: tests/ and scripts/verify-platform.sh. Demonstrate: Assert final outcomes; report blocked tests without inventing success.


## Per-character runtime and dependency index

| Character | Dependencies | Runtime | Start | Common failure |
|---|---|---|---|---|
|Ubuntu|VM hardware and disk|Ubuntu VM|`Approved make setup`|Host resources or permissions|
|Minikube|Docker and Ubuntu capacity|VM Docker driver|`APPROVE=infrastructure make cluster-up`|Driver, disk or resource failure|
|GitHub|Repository credentials and main branch|GitHub remote|`Authorized repository setup in chapter 3`|Repository access denied|
|GitHub Actions|Repository, runners and workflow permissions|Hosted PR / trusted main runners|`Authorized PR or main push`|Runner/token/gate failures|
|Maven|Java 21 and Maven Central|Build container or runner|`make build`|Dependency resolution or compilation|
|JUnit|Compiled tests and Docker for integration|Maven test JVM|`make test`|Assertion or unavailable DB runtime|
|SonarQube|Separate PostgreSQL and trusted runner|VM Compose quality profile|`docker compose --profile quality up -d sonar-db sonarqube`|Host requirement, token or gate failure|
|Docker|Docker Engine and disk|VM / development host|`make local-up`|Daemon unavailable or build failed|
|Trivy|Pinned scanner and vulnerability DB|VM / CI runner|`scripts/run-trivy.sh IMAGE`|DB unavailable or disallowed finding|
|GHCR|Package write/read authentication|GitHub Container Registry|`Strict main publication workflow`|Access denied or missing digest|
|Terraform|Providers, kubeconfig and reviewed plan|Ubuntu VM|`make infra-plan; approved make infra-apply`|Provider/schema/context failure|
|Helm|Pinned chart and CRDs|Rendering runner / Argo / Terraform|`make helm`|Invalid values or missing CRD|
|Argo CD|Git access, chart and approved image|argocd namespace|`make gitops-deploy`|Source/render/image failure|
|Vault|PVC and offline initialization custody|vault namespace|`Chapter 6 initialization/unseal`|Sealed vault or lost keys/storage|
|VSO|Vault Kubernetes auth and portal-sa|vault controller / portal Secret|`Terraform operator plus Argo Vault resources`|Role/audience/path/token-review mismatch|
|Spring Boot|db-credentials and PostgreSQL|portal namespace / Compose portal|`make local-up or make gitops-deploy`|DB auth or migration failure|
|Controller|EmployeeService and DTO|Application JVM|`Application startup`|Invalid HTTP parameters|
|DTO|Jakarta Validation|Application JVM|`Application startup`|Invalid required fields/email/salary|
|Service|EmployeeRepository and transactions|Application JVM|`Application startup`|Duplicate email or missing record|
|Repository|Hibernate/JDBC and migrated database|Application JVM|`Application startup`|DB connection/schema mismatch|
|PostgreSQL|VSO credentials and retained PVC|portal namespace / Compose db|`make local-up or make gitops-deploy`|PVC/auth/storage failure|
|Prometheus|ServiceMonitors and exporters|monitoring namespace|`PROFILE=full reviewed Terraform apply`|Target discovery/endpoint failure|
|Grafana|Prometheus uid and dashboard ConfigMap|monitoring namespace|`Full profile; make dashboards`|Datasource mismatch or missing series|
|Alertmanager|Prometheus alert rules|monitoring namespace|`Full profile; make dashboards`|Routing or absent firing rules|
|OWASP ZAP|Running Compose lab and scan authorization|Temporary Docker container|`make dast`|Network failure or findings|
|DevSec-Bot|Reachable app/cluster and approvals|VM scripts/tests|`make verify and make e2e`|Failed assertion stops dependent steps|
