# Argo CD

gitops/argo-application.yaml includes a restricted AppProject (portal namespace, known Git repository, no cluster-scoped workloads). Chart path is helm/portal-chart; values reference ../../gitops/application-values.yaml. Automated sync/selfHeal are enabled; prune is disabled and PVC deletion separately guarded. make deploy rejects missing image digests and waits for Synced/Healthy. Configure read-only private repository access separately. Never troubleshoot by force-sync/pruning persistent data. Rollback changes Git; no inbound hosted-runner access is needed.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
