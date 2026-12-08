# Troubleshooting runbooks

Never print credentials; review logs before sharing. Replace POD and IMAGE with actual names.

## Docker not running

Symptoms: Docker not running. Possible causes and interpretation: Daemon unavailable, permissions or wrong context.

Diagnostic: `docker info`.

Safe remediation: Start approved Docker service and inspect docker context ls. Verify afterward: `docker info`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Insufficient memory

Symptoms: Insufficient memory. Possible causes and interpretation: Available memory lower than configured requests.

Diagnostic: `free -m; kubectl top nodes`.

Safe remediation: Stop Sonar/builds, use lightweight profile or increase approved VM RAM. Verify afterward: `make check`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Insufficient disk space

Symptoms: Insufficient disk space. Possible causes and interpretation: Free storage below 15GiB deployment threshold.

Diagnostic: `df -h; docker system df`.

Safe remediation: Remove only reviewed unused build artifacts; preserve volumes. Verify afterward: `df -h`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Minikube startup failure

Symptoms: Minikube startup failure. Possible causes and interpretation: Driver, CPU, RAM or virtualization problem.

Diagnostic: `minikube logs --problems`.

Safe remediation: Fix diagnosed driver/resource setting before retry. Verify afterward: `kubectl get nodes`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Kubernetes node NotReady

Symptoms: Kubernetes node NotReady. Possible causes and interpretation: Node conditions reveal networking/disk/pressure failure.

Diagnostic: `kubectl describe node`.

Safe remediation: Resolve named condition; avoid deleting cluster. Verify afterward: `kubectl wait --for=condition=Ready nodes --all --timeout=180s`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## OOMKilled

Symptoms: OOMKilled. Possible causes and interpretation: Exit 137 plus OOM termination confirms memory pressure.

Diagnostic: `kubectl -n portal describe pod POD`.

Safe remediation: Profile JVM/heap, tune limits within VM budget. Verify afterward: `kubectl -n portal get pods`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## CrashLoopBackOff

Symptoms: CrashLoopBackOff. Possible causes and interpretation: Inspect startup error; not automatically memory.

Diagnostic: `kubectl -n portal logs POD --previous --tail=80`.

Safe remediation: Correct config/migration/auth based on specific error. Verify afterward: `kubectl -n portal rollout status deploy/employee-portal --timeout=180s`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Pending Pods

Symptoms: Pending Pods. Possible causes and interpretation: Events identify resources, scheduling or PVC blocker.

Diagnostic: `kubectl -n portal describe pod POD`.

Safe remediation: Correct requests or storage provisioner. Verify afterward: `kubectl -n portal get pods,pvc`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## ImagePullBackOff

Symptoms: ImagePullBackOff. Possible causes and interpretation: Inspect denied vs missing manifest vs architecture.

Diagnostic: `kubectl -n portal describe pod POD`.

Safe remediation: Check GHCR visibility/pull secret/digest architecture. Verify afterward: `kubectl -n portal rollout status deploy/employee-portal --timeout=180s`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Pending PVC

Symptoms: Pending PVC. Possible causes and interpretation: StorageClass/provisioner or disk failure.

Diagnostic: `kubectl -n portal describe pvc postgresql-data`.

Safe remediation: Repair local provisioner; never delete production PVC as first fix. Verify afterward: `kubectl -n portal get pvc`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## PostgreSQL authentication failure

Symptoms: PostgreSQL authentication failure. Possible causes and interpretation: Credentials changed without coordinated database update.

Diagnostic: `kubectl -n portal logs deploy/employee-portal --tail=50`.

Safe remediation: Follow credential rotation recovery; do not reinitialize PGDATA. Verify afterward: `make e2e`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Flyway migration failure

Symptoms: Flyway migration failure. Possible causes and interpretation: Checksum mismatch or incompatible SQL.

Diagnostic: `kubectl -n portal logs deploy/employee-portal --tail=80`.

Safe remediation: Restore original applied migration; add corrective forward migration. Verify afterward: `kubectl -n portal rollout status deploy/employee-portal --timeout=180s`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Vault sealed state

Symptoms: Vault sealed state. Possible causes and interpretation: Vault status exits 2 if sealed.

Diagnostic: `scripts/verify-vault.sh`.

Safe remediation: Use three authorized unseal shares interactively. Verify afterward: `scripts/verify-vault.sh`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Vault initialization failure

Symptoms: Vault initialization failure. Possible causes and interpretation: Storage unavailable or already initialized.

Diagnostic: `kubectl -n vault get pods,pvc`.

Safe remediation: Check status and data before attempting init; never overwrite keys. Verify afterward: `scripts/verify-vault.sh`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## VSO authentication failure

Symptoms: VSO authentication failure. Possible causes and interpretation: Role/audience/namespace/path or TokenReview mismatch.

Diagnostic: `kubectl -n portal describe vaultauth portal-auth`.

Safe remediation: Compare portal-role, portal-sa, vault audience and auth-delegator. Verify afterward: `kubectl -n portal get vaultstaticsecret portal-db`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Missing Kubernetes Secret

Symptoms: Missing Kubernetes Secret. Possible causes and interpretation: Synchronization not complete.

Diagnostic: `kubectl -n portal get vaultstaticsecret portal-db`.

Safe remediation: Repair Vault/VSO; do not add fallback password. Verify afterward: `kubectl -n portal get secret db-credentials -o name`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Terraform provider failure

Symptoms: Terraform provider failure. Possible causes and interpretation: Network or checksum/version conflict.

Diagnostic: `terraform -chdir=infra/terraform providers`.

Safe remediation: Verify registry access and locked provider versions. Verify afterward: `make terraform`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Helm installation failure

Symptoms: Helm installation failure. Possible causes and interpretation: Inspect timeout vs CRD dependency vs invalid values.

Diagnostic: `helm list -A`.

Safe remediation: Review rendered YAML and dependent CRDs; Vault wait is intentionally false. Verify afterward: `make helm`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Argo CD OutOfSync

Symptoms: Argo CD OutOfSync. Possible causes and interpretation: Source/image/render/live differences.

Diagnostic: `kubectl -n argocd get application employee-portal -o yaml`.

Safe remediation: Fix Git desired state and allow reconciliation. Verify afterward: `kubectl -n argocd get application employee-portal`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Argo CD repository authentication failure

Symptoms: Argo CD repository authentication failure. Possible causes and interpretation: Read-only repository credentials missing or expired.

Diagnostic: `kubectl -n argocd logs deploy/argocd-repo-server --tail=50`.

Safe remediation: Rotate repository credential through local Argo UI. Verify afterward: `kubectl -n argocd get application employee-portal`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## GitHub Actions failure

Symptoms: GitHub Actions failure. Possible causes and interpretation: Identify failed job and preserve artifacts.

Diagnostic: `gh run list --limit 5`.

Safe remediation: Fix named build/test/scanner prerequisite; never bypass gates. Verify afterward: `gh run view --log-failed`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## SonarQube quality gate failure

Symptoms: SonarQube quality gate failure. Possible causes and interpretation: Gate findings or connection error differ.

Diagnostic: `docker compose logs --tail=80 sonarqube`.

Safe remediation: Review Sonar project and token/network; remediate quality findings. Verify afterward: `scripts/run-sonar.sh`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Trivy vulnerability failure

Symptoms: Trivy vulnerability failure. Possible causes and interpretation: HIGH/CRITICAL known vulnerability or scanner DB failure.

Diagnostic: `cat reports/trivy-image.txt`.

Safe remediation: Upgrade reviewed dependency/base; document narrowly scoped expiry exceptions. Verify afterward: `scripts/run-trivy.sh IMAGE`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Prometheus target DOWN

Symptoms: Prometheus target DOWN. Possible causes and interpretation: Selector/port/path or endpoint unhealthy.

Diagnostic: `kubectl -n portal get servicemonitor`.

Safe remediation: Compare service labels/named ports with monitor; inspect target error. Verify afterward: `scripts/verify-health.sh`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Grafana dashboard missing data

Symptoms: Grafana dashboard missing data. Possible causes and interpretation: Missing metric series or datasource UID.

Diagnostic: `kubectl -n portal get configmap portal-dashboards`.

Safe remediation: Verify actual Prometheus series and uid prometheus. Verify afterward: `make dashboards`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## OWASP ZAP connectivity failure

Symptoms: OWASP ZAP connectivity failure. Possible causes and interpretation: Scanner network or app readiness problem.

Diagnostic: `docker compose ps`.

Safe remediation: Use fixed Compose network/target and wait for readiness. Verify afterward: `scripts/run-dast-scan.sh baseline`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.

## Application rollback failure

Symptoms: Application rollback failure. Possible causes and interpretation: Digest missing or schema backward incompatibility.

Diagnostic: `kubectl -n argocd get application employee-portal`.

Safe remediation: Choose real known-good image, preserve data, follow DBA recovery if needed. Verify afterward: `make e2e`. Escalate if the condition persists after one evidence-based correction, if data integrity is uncertain, or if privileged/destructive changes are required. Preserve diagnostics and stop dependent deployment steps.
