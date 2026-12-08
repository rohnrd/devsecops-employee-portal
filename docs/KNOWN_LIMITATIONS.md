# Known limitations

No authentication, public exposure prohibited. Single-node Kubernetes, local PVCs, standalone Vault and no HA. Current free-maintenance requirement conflicts with Boot 3.x baseline; see ADR 001. Version pins are not proof of current security support. No remote Actions run, published approved image, GitOps reconciliation, actual monitoring data, runtime scanner reports, persistence restart or recovery validation is claimed until recorded. Full schema/browser/DAST tests need tools and a running stack. Ingress is optional, disabled and requires a separately approved maintained controller. Ubuntu prerequisite installer requires explicit APPROVE=install and remains untested here. No external notifications configured. Local HTTP and shared exporter credentials must be replaced for production.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
