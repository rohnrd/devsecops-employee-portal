# Architecture blueprint (Part A)

The eight supplied PNG contents are preserved in [docs/comics](comics/README.md), numbered 00 (overview) and 01–07 (Parts A–G). Editable diagrams are in docs/diagrams. The implementation follows their request, CI, GitOps, infrastructure, secrets, monitoring, DAST and recovery flows. Differences are recorded in docs/ARCHITECTURE_DECISIONS.md.

Browser → same-origin Spring Boot static assets → REST Controller → validated DTO → transactional Service → Spring Data JPA → PostgreSQL → 2Gi PVC. REST returns 201/204/400/404/409 appropriately. Client IDs are rejected by strict JSON deserialization.

GitHub PR CI builds/tests/scans without publication. Main publication runs on a trusted self-hosted Ubuntu runner, waits for Sonar quality gate, scans the exact image, pushes GHCR, then proposes a digest-only GitOps PR. Argo CD pulls main outbound; hosted runners never contact the cluster.

Terraform owns argocd/vault/monitoring/portal namespaces, Argo CD, Vault, VSO and the combined monitoring Helm release. That release owns Grafana, Alertmanager, Node Exporter and kube-state-metrics: separate duplicate installations would conflict. Terraform also owns Vault TokenReview ClusterRoleBinding. Argo CD owns only namespaced application chart resources. VSO owns db-credentials. Flyway owns database schema. No two controllers own the same resource.

Vault uses persistent standalone file storage, KV v2 and Kubernetes audience vault. portal-sa can read only secret/data/db-credentials via portal-role. No arbitrary Kubernetes RBAC is granted to the application. PostgreSQL cannot start without the synchronized Secret. Secret changes require coordinated password/environment rotation.

Full platform target: 10GiB VM/4CPU, 6GiB cluster/3CPU; requests intentionally leave system headroom. Resource limits do not guarantee the full stack fits under load. Run Sonar, local builds and ZAP sequentially outside the cluster. Lightweight omits kube-prometheus-stack; disable monitoring CRDs in values. PostgreSQL/Vault use single-node local storage with no HA or replication.

All UI access uses loopback port-forward. Ingress is optional and disabled. HTTP is a lab-only exception for in-cluster Vault, database, metrics and forwarded UIs; no public exposure is permitted. Production requires OIDC/RBAC, TLS, separate management networks, restricted metrics, hardened registry access, encrypted replicated storage, tested backups and multi-node availability.
