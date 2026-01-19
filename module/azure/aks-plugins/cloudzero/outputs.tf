# CloudZero Agent Module Outputs

output "cloudzero_enabled" {
  description = "Whether CloudZero agent is enabled"
  value       = var.install_cloudzero_agent
}

output "cloudzero_namespace" {
  description = "Namespace where CloudZero agent is deployed"
  value       = var.install_cloudzero_agent ? var.cloudzero_namespace : null
}

output "cloudzero_release_name" {
  description = "Name of the CloudZero Helm release"
  value       = var.install_cloudzero_agent ? helm_release.cloudzero_agent[0].name : null
}

output "cloudzero_status" {
  description = "Status of the CloudZero Helm release"
  value       = var.install_cloudzero_agent ? helm_release.cloudzero_agent[0].status : null
}

output "cloudzero_version" {
  description = "Version of CloudZero agent installed"
  value       = var.install_cloudzero_agent ? helm_release.cloudzero_agent[0].version : null
}

output "cloudzero_chart_version" {
  description = "CloudZero Helm chart version"
  value       = var.install_cloudzero_agent ? var.cloudzero_chart_version : null
}

output "docker_registry_secret_created" {
  description = "Whether Docker registry pull secret was created"
  value       = var.install_cloudzero_agent && var.create_docker_registry_secret
}