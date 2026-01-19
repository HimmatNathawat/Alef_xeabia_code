variable "install_plugins" {
  description = "If true, Kubernetes/Helm/kubectl plugin resources will be created. Use two-phase apply: create cluster first, then set to true and apply to install plugins."
  type        = bool
  default     = true
}
