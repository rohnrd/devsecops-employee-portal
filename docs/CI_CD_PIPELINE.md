# CI and GitOps

The validate job runs on ubuntu-24.04 for PRs and main, tests PostgreSQL via Testcontainers, packages UI, builds image, checks Helm/Terraform and runs strict Trivy. The publish job depends on validate, runs only main on portal-trusted, gates Sonar, rebuilds and scans the exact image, emits SBOM, pushes GHCR and opens a GitOps PR. It checks remote main SHA before publication. Concurrency cancels stale runs. GitOps/docs-only commits do not recurse. Artifact uploads retain reports even after failure. SARIF upload is optional and not enabled; JSON reports remain artifacts. No release-version tag is generated automatically; SHA plus immutable digest identifies releases.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
