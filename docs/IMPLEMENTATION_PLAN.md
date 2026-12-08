# Implementation roadmap (Part B)

1. Discover workspace, references, remote and tooling; preserve supplied PNGs.
2. Build layered Java API, safe responsive frontend, Flyway schema and tests.
3. Package same-origin assets into JAR; create Compose and prove local execution when Docker is available.
4. Generate/pin Terraform platform and validate charts; apply only on approved Ubuntu lab.
5. Initialize/unseal Vault securely, configure least-privilege Kubernetes auth and VSO.
6. Deploy retained PostgreSQL storage/application by digest with probes and resource limits.
7. Enforce CI/Sonar/Trivy gates, publish GHCR and propose a GitOps PR after explicit remote setup.
8. Verify Argo reconciliation and monitoring targets/dashboards/alerts.
9. Run authorized ZAP, CRUD, drift, persistence, backup/restore and known-good rollback.
10. Audit contracts and record actual results in IMPLEMENTATION_STATUS.md and FINAL_VALIDATION_REPORT.md.

Missing runtimes or credentials block dependent validation, not independent source creation. No infrastructure was applied or code pushed during implementation. Build tools installed only into ignored .local after checksum verification. See status tracker for the actual evidence and unfinished gates.
