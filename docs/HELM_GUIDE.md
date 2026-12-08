# Application chart

make helm lints/renders with digest enforcement explicitly disabled for offline syntax validation only. Runtime defaults require a real approved SHA256 digest. Use helm template employee-portal helm/portal-chart -f gitops/application-values.yaml --namespace portal for deployment-equivalent rendering. VSO and monitoring CRDs must be installed first, or disable vault.enabled/monitoring.enabled for isolated tests. Argo owns chart resources, not Terraform. Run kubectl -n portal apply --dry-run=server -f /tmp/portal-rendered.yaml only against the correct cluster with installed CRDs; offline render is not Kubernetes schema validation.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
