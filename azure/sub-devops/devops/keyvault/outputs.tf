# Key Vault Outputs

output "key_vault_id" {
  description = "The ID of the Key Vault"
  value       = module.devops_keyvault.key_vault_id
}

output "key_vault_name" {
  description = "The name of the Key Vault"
  value       = module.devops_keyvault.key_vault_name
}

output "key_vault_uri" {
  description = "The URI of the Key Vault"
  value       = module.devops_keyvault.key_vault_uri
}

output "key_vault_resource_id" {
  description = "The resource ID of the Key Vault"
  value       = module.devops_keyvault.key_vault_resource_id
}

# Private Endpoint Outputs
# output "private_endpoint_id" {
#   description = "The ID of the Key Vault private endpoint"
#   value       = module.keyvault_private_endpoint.endpoints["vault"].id
# }

# output "keyvault_private_fqdn" {
#   description = "The private FQDN of the Key Vault"
#   value       = module.keyvault_private_endpoint.endpoints["vault"].fqdn
# }

# Log Analytics Integration Outputs
output "log_analytics_workspace_id" {
  description = "The ID of the Log Analytics workspace used for diagnostics"
  value       = data.azurerm_log_analytics_workspace.nprod_law.id
}

output "log_analytics_workspace_name" {
  description = "The name of the Log Analytics workspace used for diagnostics"
  value       = data.azurerm_log_analytics_workspace.nprod_law.name
}
