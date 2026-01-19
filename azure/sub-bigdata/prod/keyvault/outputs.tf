# Key Vault Outputs

output "key_vault_id" {
  description = "The ID of the Key Vault"
  value       = module.bg_prod_keyvault.key_vault_id
}

output "key_vault_name" {
  description = "The name of the Key Vault"
  value       = module.bg_prod_keyvault.key_vault_name
}

output "key_vault_uri" {
  description = "The URI of the Key Vault"
  value       = module.bg_prod_keyvault.key_vault_uri
}

output "key_vault_resource_id" {
  description = "The resource ID of the Key Vault"
  value       = module.bg_prod_keyvault.key_vault_resource_id
}







