# CNI Metrics Helper Module Outputs

output "cni_metrics_helper_enabled" {
  description = "Whether CNI Metrics Helper is enabled"
  value       = var.install_cni_metrics_helper
}

output "cni_metrics_helper_namespace" {
  description = "Namespace where CNI Metrics Helper is deployed"
  value       = var.install_cni_metrics_helper ? var.namespace : null
}

output "cni_metrics_helper_release_name" {
  description = "Name of the CNI Metrics Helper deployment"
  value       = var.install_cni_metrics_helper ? kubernetes_deployment.cni_metrics_helper[0].metadata[0].name : null
}

output "cni_metrics_helper_status" {
  description = "Status of the CNI Metrics Helper deployment"
  value       = var.install_cni_metrics_helper ? "deployed" : null
}

output "cni_metrics_helper_version" {
  description = "Version of CNI Metrics Helper installed"
  value       = var.install_cni_metrics_helper ? var.cni_metrics_helper_version : null
}
