# Run Application — DevSecOps City

## 1. Project overview

The browser loads local HTML/CSS/JS from the Spring Boot JAR. Fetch calls the same-origin REST API. Controllers validate DTOs, services enforce rules, repositories use Hibernate/JDBC, and PostgreSQL persists records. Flyway owns the schema. Docker packages the JAR; Terraform installs platform controllers; Argo CD pulls desired application state from Git. Vault credentials flow through VSO, not CI. Prometheus collects metrics and Grafana displays them.

## 2. Hardware and software

Target: Ubuntu 24.04 LTS VM, 10 GB RAM, 4 vCPU, at least 30 GB disk (15 GB free), Internet. Host baseline 16 GB RAM with about 6 GB reserved for the host. Minikube defaults to 6144 MiB and 3 CPUs. AMD64 and ARM64 are supported only where each pinned image/chart supports them; verify manifests before deployment. The development machine may be a Mac; deployment scripts explicitly reject non-Ubuntu hosts.

Run `make check`. Configure `MINIKUBE_MEMORY` and `MINIKUBE_CPUS` if needed. Full monitoring and Sonar/ZAP/image builds should run sequentially. Detailed official installation sources and checksum guidance: docs/INSTALLATION_GUIDE.md. On the Ubuntu VM only, review `scripts/setup-prereqs.sh`, then use `APPROVE=install make setup` and `export PATH="$PWD/.local/bin:$PATH"`. This performs privileged package installation only after that explicit approval. Do not install privileged software without approval.

## 3. GitHub repository setup

The detected repository is https://github.com/rohnrd/devsecops-employee-portal.git. Clone with `git clone https://github.com/rohnrd/devsecops-employee-portal.git` and `cd devsecops-employee-portal`. Use feature branches and reviewed PRs into main. Authenticate Git using your credential manager or SSH; never embed tokens in URLs.

Enable Actions and GHCR package write permissions for the publishing job. Set variable `SECURITY_MODE=STRICT`, variable `SONAR_HOST_URL=http://127.0.0.1:9000`, and secret `SONAR_TOKEN` (project analysis token). The self-hosted runner must reach that local URL. GITHUB_TOKEN supplies GHCR and GitOps PR permissions; no PAT is needed for public source. Enable workflow-created PRs if repository policy permits. Branch protection should require CI / validate; avoid path-filtering required checks without branch-rule consideration. Publication needs a trusted runner labelled `portal-trusted`; see scripts/setup-github-runner.sh and docs/GITHUB_SETUP.md. Never execute fork PRs on that runner.

GHCR may be public or private. For private images, create a `ghcr-pull` secret interactively using a read:packages credential and set `imagePullSecrets: [{name: ghcr-pull}]` in GitOps values. Keep token files mode 600 outside Git; prefer `kubectl create secret generic ... --from-file=.dockerconfigjson=... --type=kubernetes.io/dockerconfigjson`. For private source, configure Argo CD repository read-only credentials through its local UI. Never grant CI inbound access to Minikube.

## 4. VS Code

Open the repository with `code .`. Recommended extensions: Java Extension Pack, Spring Boot Extension Pack, Docker, Kubernetes, HashiCorp Terraform and YAML. Open Terminal > New Terminal; run commands from repository root. Java 21 and Maven must be in PATH for host builds; Docker builds include them. Use Maven tests before committing. Use kubectl only after confirming the intended context with `kubectl config current-context`.

## 5. Simplest option: no Kubernetes

```bash
make check
make configure
scripts/vendor-assets.sh
make local-up
make e2e
docker compose logs --tail=100 portal
```

Browse http://127.0.0.1:8080 and Swagger at /swagger-ui/index.html. The DB has no host-exposed port. `.env` is generated locally mode 600 with unique passwords and excluded from Git. There are no fallback passwords. Demo seed data is installed by Flyway only under profile demo. Changing seed files after Flyway has run is prohibited; add a migration.

For host Java builds, install Java 21/Maven then run `make test` (Docker must work for Testcontainers). To run Java directly, provide DB_HOST/DB_PORT/DB_NAME/DB_USER/DB_PASSWORD, build with `make build`, then `java -jar backend/target/employee-portal.jar`. The database must already be reachable. Do not export .env via shell evaluation from untrusted sources.

Stop with `make local-down`; volumes remain intact.

## 6. Full platform sequence (Ubuntu only)

These operations are deliberately separate and resumable. Inspect existing state before repeating any initialization. Explicit APPROVE variables are action-specific acknowledgements, not authorization to delete data.

```bash
make check
APPROVE=infrastructure scripts/start-minikube.sh
# Namespaces/controller bootstrap first; lightweight avoids Grafana secret dependency.
PROFILE=lightweight make plan
# Review the displayed saved plan.
APPROVE=infrastructure make apply
APPROVE=vault-init make vault-init
make vault-unseal
APPROVE=vault-config make vault-config
# Initialize Grafana credentials once, then install the full monitoring profile.
APPROVE=infrastructure make monitor-config
PROFILE=full make plan
APPROVE=infrastructure make apply
# Vault ServiceMonitor is enabled by the Terraform-managed Vault chart in full profile.
make helm
```

Store the generated Vault initialization output offline in separate secure custody. Unseal prompts for three distinct keys. Configuration prompts for the root token interactively; never paste tokens into command arguments. Revoke the root token after successful bootstrap. The local HTTP exception is documented in docs/SECURITY_ARCHITECTURE.md.

Create the Sonar project, configure runner/token/variables, review and push code only after explicit authorization, and let main CI pass all strict gates. Merge the resulting GitOps image PR only after checking its immutable digest. The initial `image.digest` is intentionally blank; deployment fails until an approved published image exists.

```bash
# After approved image digest is committed to main and registry/repository access is ready:
make deploy
kubectl -n portal get vaultstaticsecret portal-db
kubectl -n portal get secret db-credentials -o name
kubectl -n portal get pods,pvc
kubectl -n argocd get application employee-portal
```

For lightweight deployment set `monitoring.enabled: false` in GitOps values before deployment; otherwise ServiceMonitor CRDs must exist. Exporter can remain enabled or be disabled explicitly. No workloads initialize without the VSO credential Secret. Credentials remain consistent between database and application.

## 7. Access all applications

`make dashboards` prints exact port-forward commands. Run each in a separate terminal:

```bash
kubectl -n portal port-forward svc/employee-portal 8080:8080 --address 127.0.0.1
kubectl -n argocd port-forward svc/argocd-server 8443:80 --address 127.0.0.1
kubectl -n vault port-forward svc/vault 8200:8200 --address 127.0.0.1
kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-prometheus 9090:9090 --address 127.0.0.1
kubectl -n monitoring port-forward svc/monitoring-grafana 3000:80 --address 127.0.0.1
kubectl -n monitoring port-forward svc/monitoring-kube-prometheus-alertmanager 9093:9093 --address 127.0.0.1
```

All these lab endpoints use http on loopback, including Argo at http://127.0.0.1:8443. Ingress is disabled by default. To enable it, install and pin a maintained Traefik controller separately, then set ingress.enabled and map portal.local locally. The retired NGINX design is not installed.

Argo initial password: read `argocd-initial-admin-secret` key password locally, for example `kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 --decode`. Grafana credentials: `kubectl -n monitoring get secret grafana-admin -o jsonpath='{.data.password}' | base64 --decode`. These commands intentionally reveal passwords only on your own terminal; do not paste output into logs or tickets. Rotate initial credentials. Vault UI uses a scoped token after bootstrap. Sonar Compose: `docker compose --profile quality up -d sonar-db sonarqube`, then http://127.0.0.1:9000. Change the vendor initial admin credential immediately in the UI; no default is hardcoded here.

## 8. Security scans

Create a Sonar project named devsecops-employee-portal and a project token. Supply SONAR_TOKEN securely and SONAR_HOST_URL then run `scripts/run-sonar.sh`. It waits for the quality gate. Sonar Community does not provide every commercial branch/PR analysis feature. Only trusted main uses the persistent runner.

```bash
scripts/run-trivy.sh employee-portal:1.0.0
scripts/run-dast-scan.sh baseline
# Optional active API testing modifies synthetic data and requires separate approval:
APPROVE=active-scan scripts/run-dast-scan.sh api
```

Trivy reports and CycloneDX SBOM are in reports/. ZAP HTML/JSON are in reports/zap/. Baseline exit 0 means no configured WARN/FAIL findings; 1 means FAIL, 2 WARN and 3 tool error. Warnings remain visible. The fixed Compose service target cannot be overridden to an arbitrary website. Test against disposable synthetic data and back it up first. Strict mode never publishes with missing scans; DEMO is local-only and reports unavailable scans as NOT RUN.

## 9. End-to-end validation

```bash
make audit
make test
make helm
make terraform
make e2e
APPROVE=drift-test make drift
make backup
APPROVE=restore-test make restore FILE=database/backup/CHOSEN.dump
```

Expected results are not actual evidence. E2E should create/read/update/delete a unique employee and clean up on failure, reject duplicate email/invalid data/client IDs, and verify assets/OpenAPI/metrics. Testcontainers should apply migrations to real PostgreSQL. Drift should restore configured replicas and wait for availability. Backup should be nonempty; restore must target an isolated new database.

For automated real-target/rule/dashboard checks after full-profile deployment run `make verify-monitoring`. It reads Grafana credentials only into memory and never puts them in process arguments. For metrics, check Prometheus /targets for employee-portal and postgres-exporter UP, query http_server_requests_seconds_count, jvm_memory_used_bytes, pg_up and vault_core_unsealed. Grafana should show six imported dashboards with Prometheus datasource uid prometheus. Check Prometheus /rules and Alertmanager /#/alerts. A blank dashboard is not a successful test.

For persistence: create a synthetic record, capture its ID, delete only the PostgreSQL pod with explicit operational approval, wait for StatefulSet readiness, and GET the same ID. Delete the synthetic record afterward. Rollback requires a real previous known-good digest. Actual results belong in docs/FINAL_VALIDATION_REPORT.md.

## 10. Daily startup/shutdown

`make local-down` stops Compose without deleting volumes. `make stop` stops Minikube without deleting it. After reboot, start Docker, run `APPROVE=infrastructure scripts/start-minikube.sh`, unseal Vault, then verify Argo and workloads. Do not rerun Vault init. Resume from the failed step after diagnostics; Terraform and Argo reconcile existing state. Do not run full bootstrap when only unsealing is needed.

## 11. Backup and rollback

`make backup` stores a private PostgreSQL custom-format dump in ignored database/backup. Copy encrypted backups offline; a local dump on the same VM is not disaster recovery. `APPROVE=restore-test make restore FILE=...` restores only to a new isolated database and counts employees. Main-database restoration is a manual maintenance procedure in docs/DISASTER_RECOVERY.md.

Use `make rollback DIGEST=sha256:KNOWN_GOOD_64_HEX` to prepare a local values change. Review, commit and push only with explicit authorization. Merge the GitOps PR, wait for Synced/Healthy, then run e2e. Application rollback does not reverse Flyway migrations; use backward-compatible schema changes.

## 12. Uninstallation

Non-destructive: `make local-down` and `make stop`. Credentials, volumes and backups remain. Destructive VM lab deletion: only after explicit approval and verified backups, run `APPROVE=destroy-data scripts/cleanup-lab.sh destroy`. It removes the Minikube cluster and its local volumes, including Vault storage. Terraform namespace prevent_destroy intentionally blocks casual namespace removal. Never remove this protection as a routine fix. No destructive command has been run during repository creation.

## Guided deployment and diagnostics

`make doctor` checks tool runtimes, Docker availability, cluster connectivity, Git remote and Vault status with bounded timeouts. `make lab-up` is a staged guide: START_STAGE=1 checks and starts the cluster, 2 generates a reviewable plan and stops, 3 applies only with APPROVE=infrastructure then pauses for secure Vault setup, 4 checks Vault and prepares optional full monitoring, 5 validates registry/repository access and deploys GitOps, 6 runs platform checks, and 7 prints access instructions. Resume only after completing the requested step. `PROFILE=full` selects monitoring. No stage treats a previous marker as proof of current health. Actual readiness output is reports/platform-validation.txt; it is not a claim that security/recovery/metrics validation passed.

Additional targets: `make cluster-up`, `make infra-plan`, `make infra-apply`, `make vault-configure`, `make vault-verify`, `make gitops-deploy`, `make verify`, `make sonar`, `make trivy IMAGE=...`, `make dast`, `make drift-test`, `make diagnostics`, `make cleanup`. `APPROVE=persistence-test make persistence-test` requires a running loopback application port-forward and restarts only the PostgreSQL pod to verify one synthetic record survives.
