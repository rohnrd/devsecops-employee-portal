# Vault and VSO

See RUN_APPLICATION.md chapter 6. make vault-init writes .local/vault-init.json mode 600 after checking initialized state; transfer keys to separate offline custody. make vault-unseal uses interactive prompts for three shares. APPROVE=vault-config make vault-config configures KV v2, Kubernetes auth, policy and audience-bound portal-role. Vault uses its in-cluster service account token for TokenReview with Terraform-owned auth-delegator binding. VSO uses portal-sa and synchronizes username/password into portal/db-credentials every 60s. Never edit that generated Secret manually. Updating KV does not change an existing PostgreSQL password or environment variables. Rotation is coordinated in OPERATIONS_GUIDE.md.

See [RUN_APPLICATION.md](../RUN_APPLICATION.md) for the ordered execution manual and [FINAL_VALIDATION_REPORT.md](FINAL_VALIDATION_REPORT.md) for actual evidence.
