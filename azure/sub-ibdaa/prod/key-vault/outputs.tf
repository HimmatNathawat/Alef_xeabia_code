# Key Vault Outputs

output "key_vault_id" {
  description = "The ID of the Key Vault"
  value       = module.keyvault.key_vault_id
}

output "key_vault_name" {
  description = "The name of the Key Vault"
  value       = module.keyvault.key_vault_name
}

output "key_vault_uri" {
  description = "The URI of the Key Vault"
  value       = module.keyvault.key_vault_uri
}

output "key_vault_resource_id" {
  description = "The resource ID of the Key Vault"
  value       = module.keyvault.key_vault_resource_id
}
# Log Analytics Integration Outputs
output "log_analytics_workspace_id" {
  description = "The ID of the Log Analytics workspace used for diagnostics"
  value       = data.azurerm_log_analytics_workspace.global_workspace.id
}

output "log_analytics_workspace_name" {
  description = "The name of the Log Analytics workspace used for diagnostics"
  value       = data.azurerm_log_analytics_workspace.global_workspace.name
}