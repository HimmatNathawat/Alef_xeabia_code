# External DNS Module Outputs

output "external_dns_enabled" {
  description = "Whether External DNS is enabled"
  value       = true
}

output "external_dns_namespace" {
  description = "Namespace where External DNS is deployed"
  value       = var.namespace
}

output "external_dns_release_name" {
  description = "Name of the External DNS Helm release"
  value       = helm_release.external_dns.name
}

output "external_dns_status" {
  description = "Status of the External DNS Helm release"
  value       = helm_release.external_dns.status
}

output "external_dns_version" {
  description = "Version of External DNS installed"
  value       = var.external_dns_version
}

# Managed Identity Outputs
output "workload_identity_id" {
  description = "ID of the created Azure User Assigned Managed Identity (if create_workload_identity is true)"
  value       = var.create_workload_identity && length(azurerm_user_assigned_identity.external_dns) > 0 ? azurerm_user_assigned_identity.external_dns[0].id : null
}

output "workload_identity_client_id" {
  description = "Client ID of the Azure User Assigned Managed Identity (created or provided)"
  value       = local.workload_identity_client_id != "" ? local.workload_identity_client_id : null
}

output "workload_identity_principal_id" {
  description = "Principal ID of the created Azure User Assigned Managed Identity (if create_workload_identity is true)"
  value       = var.create_workload_identity && length(azurerm_user_assigned_identity.external_dns) > 0 ? azurerm_user_assigned_identity.external_dns[0].principal_id : null
}
