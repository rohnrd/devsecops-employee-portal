# Terraform

make plan initializes providers, validates and saves the plan in ignored .local/platform.tfplan. Inspect it before APPROVE=infrastructure make apply. Namespace prevent_destroy protects platform state. Vault wait=false is intentional; initialize/unseal afterward. Full monitoring requires an existing grafana-admin Secret generated once by make monitor-config. Lightweight creates namespaces/Argo/Vault/VSO only. Commit the generated .terraform.lock.hcl after provider verification; never commit state, plans or tfvars containing credentials. Remote backend/locking is a production extension.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
