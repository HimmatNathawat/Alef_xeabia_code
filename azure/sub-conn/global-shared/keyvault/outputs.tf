# Key Vault Outputs

output "key_vault_id" {
  description = "The ID of the Key Vault"
  value       = module.global_keyvault.key_vault_id
}

output "key_vault_name" {
  description = "The name of the Key Vault"
  value       = module.global_keyvault.key_vault_name
}

output "key_vault_uri" {
  description = "The URI of the Key Vault"
  value       = module.global_keyvault.key_vault_uri
}

output "key_vault_resource_id" {
  description = "The resource ID of the Key Vault"
  value       = module.global_keyvault.key_vault_resource_id
}

# Pusher Webhook Key Secret Outputs (commented out - secret managed manually)
# output "pusher_webhook_key_secret_id" {
#   description = "The ID of the pusher-webhook-key secret in Key Vault"
#   value       = azurerm_key_vault_secret.pusher_webhook_key.id
# }

# output "pusher_webhook_key_secret_name" {
#   description = "The name of the pusher-webhook-key secret in Key Vault"
#   value       = azurerm_key_vault_secret.pusher_webhook_key.name
# }

# Log Analytics Integration Outputs
output "log_analytics_workspace_id" {
  description = "The ID of the Log Analytics workspace used for diagnostics"
  value       = data.azurerm_log_analytics_workspace.global_law.id
}

output "log_analytics_workspace_name" {
  description = "The name of the Log Analytics workspace used for diagnostics"
  value       = data.azurerm_log_analytics_workspace.global_law.name
}
