variable "kubeconfig" {
  type    = string
  default = "~/.kube/config"
}
variable "context" {
  type    = string
  default = "minikube"
}
variable "profile" {
  type    = string
  default = "lightweight"
  validation {
    condition     = contains(["lightweight", "full"], var.profile)
    error_message = "Use lightweight or full."
  }
}
