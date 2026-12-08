resource "kubernetes_namespace_v1" "platform" {
  for_each = local.namespaces
  metadata { name = each.key }
  lifecycle { prevent_destroy = true }
}
resource "helm_release" "argocd" {
  name       = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = "8.3.0"
  namespace  = kubernetes_namespace_v1.platform["argocd"].metadata[0].name
  timeout    = 600
  values     = [file("${path.module}/values/argocd.yaml")]
}
resource "helm_release" "vault" {
  name       = "vault"
  repository = "https://helm.releases.hashicorp.com"
  chart      = "vault"
  version    = "0.30.1"
  namespace  = kubernetes_namespace_v1.platform["vault"].metadata[0].name
  wait       = false # initialized/unsealed manually after Helm creates the pod
  values = [file("${path.module}/values/vault.yaml"), yamlencode({
    serverTelemetry = { serviceMonitor = { enabled = local.full, selectors = { release = "monitoring" }, interval = "30s" } }
  })]
  depends_on = [helm_release.monitoring]
}
resource "helm_release" "vso" {
  name       = "vault-secrets-operator"
  repository = "https://helm.releases.hashicorp.com"
  chart      = "vault-secrets-operator"
  version    = "0.10.0"
  namespace  = kubernetes_namespace_v1.platform["vault"].metadata[0].name
  timeout    = 600
  values     = [file("${path.module}/values/vso.yaml")]
  depends_on = [helm_release.vault]
}
resource "helm_release" "monitoring" {
  count      = local.full ? 1 : 0
  name       = "monitoring"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = "77.5.0"
  namespace  = kubernetes_namespace_v1.platform["monitoring"].metadata[0].name
  timeout    = 900
  values     = [file("${path.module}/values/monitoring.yaml")]
}
resource "kubernetes_cluster_role_binding_v1" "vault_review" {
  metadata { name = "vault-tokenreview" }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = "system:auth-delegator"
  }
  subject {
    kind      = "ServiceAccount"
    name      = "vault"
    namespace = kubernetes_namespace_v1.platform["vault"].metadata[0].name
  }
}
