# Key Vault Module Outputs

output "key_vault_id" {
  description = "The ID of the Key Vault"
  value       = azurerm_key_vault.this.id
}

output "key_vault_name" {
  description = "The name of the Key Vault"
  value       = azurerm_key_vault.this.name
}

output "key_vault_uri" {
  description = "The URI of the Key Vault"
  value       = azurerm_key_vault.this.vault_uri
}

output "key_vault_resource_id" {
  description = "The resource ID of the Key Vault"
  value       = azurerm_key_vault.this.id
}

output "key_vault_tenant_id" {
  description = "The tenant ID of the Key Vault"
  value       = azurerm_key_vault.this.tenant_id
}

output "key_vault_enabled_for_disk_encryption" {
  description = "Whether the Key Vault is enabled for disk encryption"
  value       = azurerm_key_vault.this.enabled_for_disk_encryption
}

output "key_vault_enable_rbac_authorization" {
  description = "Whether RBAC authorization is enabled"
  value       = azurerm_key_vault.this.access_policy == null
}

# Private Endpoint Outputs
output "private_endpoint_id" {
  description = "The ID of the private endpoint"
  value       = var.enable_private_endpoint ? azurerm_private_endpoint.keyvault[0].id : null
}

output "private_endpoint_ip_address" {
  description = "The private IP address of the private endpoint"
  value       = var.enable_private_endpoint ? azurerm_private_endpoint.keyvault[0].private_service_connection[0].private_ip_address : null
}
