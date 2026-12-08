output "namespaces" { value = keys(kubernetes_namespace_v1.platform) }
output "profile" { value = var.profile }
