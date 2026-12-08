# DevSecOps City — Employee Management Portal

A synthetic employee directory with a same-origin Java 21 / Spring Boot application, PostgreSQL, and a local Ubuntu 24.04 DevSecOps learning platform.

Start with [QUICKSTART.md](QUICKSTART.md), then [RUN_APPLICATION.md](RUN_APPLICATION.md). Read [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) and [the validation report](docs/FINAL_VALIDATION_REPORT.md) before treating anything as tested.

```bash
make configure
scripts/vendor-assets.sh
make local-up
make e2e
```

Open http://127.0.0.1:8080. Docker Engine with Compose is required. No production authentication is implemented: **never expose this portal publicly**. Only fictional example.test data is permitted.

Application: REST CRUD, validation, case-insensitive duplicate email protection, search, department filters, pagination, sorting, dashboard, OpenAPI and Prometheus metrics. Frontend assets are packaged into the executable JAR.

Platform: Terraform owns namespaces and controllers; Argo CD owns the application chart; Vault/VSO supplies shared database credentials. Full monitoring uses kube-prometheus-stack (including Grafana, Alertmanager, node-exporter and kube-state-metrics). Lightweight omits monitoring controllers and disables monitoring CRDs at application deployment.

The implementation is a local reference lab, not a production HA system. Strict publication requires scanner gates and a trusted main-only self-hosted runner. No infrastructure has been applied and no remote changes are authorized by generating this repository.

Architecture and resource boundaries: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md). Source references, version support caveats and pins: [docs/VERSION_MATRIX.md](docs/VERSION_MATRIX.md).

Learn the project visually with the [numbered comic reading guide](docs/comics/README.md): overview **00**, then Parts A–G **01–07**.
