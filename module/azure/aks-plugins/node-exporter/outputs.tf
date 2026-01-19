# AKS Node Exporter Outputs

# Installation Status
output "node_exporter_installed" {
  description = "Whether Node Exporter has been installed"
  value       = var.install_node_exporter
}

output "node_exporter_namespace" {
  description = "Kubernetes namespace where Node Exporter is deployed"
  value       = var.namespace
}

output "node_exporter_version" {
  description = "Installed Node Exporter version"
  value       = var.node_exporter_version
}

# Helm Release Information
output "helm_release_name" {
  description = "Name of the Helm release"
  value       = var.helm_release_name
}

# output "helm_release_status" {
#   description = "Status of the Helm release"
#   value       = var.install_node_exporter ? helm_release.node_exporter[0].status : null
# }

# ServiceMonitor Information
output "service_monitor_enabled" {
  description = "Whether ServiceMonitor is enabled"
  value       = var.enable_service_monitor
}

output "service_monitor_namespace" {
  description = "Namespace for ServiceMonitor"
  value       = var.service_monitor_namespace
}

# Configuration Information
output "host_network_enabled" {
  description = "Whether host network is enabled"
  value       = var.host_network
}

output "host_pid_enabled" {
  description = "Whether host PID is enabled"
  value       = var.host_pid
}

output "host_root_fs_mount_enabled" {
  description = "Whether host root filesystem mount is enabled"
  value       = var.host_root_fs_mount
}

# Security Information
output "rbac_enabled" {
  description = "Whether RBAC is enabled"
  value       = var.rbac_enabled
}

output "service_account_created" {
  description = "Whether service account is created"
  value       = var.service_account_create
}

# Resource Information
output "resources" {
  description = "Resource configuration for Node Exporter"
  value       = var.resources
}

# Tags
output "tags" {
  description = "Tags applied to Node Exporter resources"
  value       = var.tags
}
