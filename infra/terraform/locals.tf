locals {
  namespaces = toset(["argocd", "vault", "monitoring", "portal"])
  full       = var.profile == "full"
}
