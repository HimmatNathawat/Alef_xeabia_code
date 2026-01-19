# ACR Deployment Outputs

# Basic Information
output "acr_id" {
  description = "ID of the Azure Container Registry"
  value       = module.acr_registry.acr_id
}

output "acr_name" {
  description = "Name of the Azure Container Registry"
  value       = module.acr_registry.acr_name
}

output "acr_login_server" {
  description = "Login server URL of the Azure Container Registry"
  value       = module.acr_registry.acr_login_server
}

# Network Information
output "acr_public_network_access_enabled" {
  description = "Whether public network access is enabled"
  value       = module.acr_registry.acr_public_network_access_enabled
}

# Identity Information
output "acr_identity" {
  description = "Identity information of the ACR"
  value       = module.acr_registry.acr_identity
}

# SKU Information
output "acr_sku" {
  description = "SKU of the Azure Container Registry"
  value       = module.acr_registry.acr_sku
}

# Private Endpoint Information
output "acr_private_endpoint_id" {
  description = "ID of the private endpoint"
  value       = module.acr_private_endpoint.endpoints["acr"].id
}

output "acr_private_endpoint_fqdn" {
  description = "FQDN of the private endpoint"
  value       = module.acr_private_endpoint.endpoints["acr"].fqdn
}

output "acr_private_endpoint_name" {
  description = "Name of the private endpoint"
  value       = module.acr_private_endpoint.endpoints["acr"].name
}

# Network Rule Set - COMMENTED OUT DUE TO SERVICE ENDPOINT ISSUE
# output "acr_network_rule_set" {
#   description = "Network rule set of the ACR"
#   value       = module.acr_registry.acr_network_rule_set
# }

# Retention and Trust Policies removed - these are separate resources

# Key Vault Integration
output "acr_admin_credentials" {
  description = "ACR admin credentials stored in Key Vault"
  value = {
    username              = module.acr_registry.acr_admin_username
    password_secret_name  = module.acr_registry.acr_key_vault_integration.secret_name
    key_vault_name        = data.azurerm_key_vault.ibdaa_prod_keyvault.name
    key_vault_id          = module.acr_registry.acr_key_vault_integration.key_vault_id
    key_vault_integration = module.acr_registry.acr_key_vault_integration
  }
  sensitive = true
}

# Tags
output "acr_tags" {
  description = "Tags applied to the ACR"
  value       = module.acr_registry.acr_tags
}
