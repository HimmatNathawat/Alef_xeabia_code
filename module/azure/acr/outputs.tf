# ACR Module Outputs

# Basic Information
output "acr_id" {
  description = "ID of the Azure Container Registry"
  value       = azurerm_container_registry.acr.id
}

output "acr_name" {
  description = "Name of the Azure Container Registry"
  value       = azurerm_container_registry.acr.name
}

output "acr_login_server" {
  description = "Login server URL of the Azure Container Registry"
  value       = azurerm_container_registry.acr.login_server
}

output "acr_admin_username" {
  description = "Admin username of the Azure Container Registry"
  value       = azurerm_container_registry.acr.admin_username
  sensitive   = true
}

output "acr_admin_password" {
  description = "Admin password of the Azure Container Registry"
  value       = azurerm_container_registry.acr.admin_password
  sensitive   = true
}

# Network Information
output "acr_public_network_access_enabled" {
  description = "Whether public network access is enabled"
  value       = azurerm_container_registry.acr.public_network_access_enabled
}

# Identity Information
output "acr_identity" {
  description = "Identity information of the ACR"
  value = {
    principal_id = azurerm_container_registry.acr.identity[0].principal_id
    tenant_id    = azurerm_container_registry.acr.identity[0].tenant_id
    type         = azurerm_container_registry.acr.identity[0].type
  }
}

output "identity_principal_id" {
  description = "Principal ID of the ACR managed identity"
  value       = azurerm_container_registry.acr.identity[0].principal_id
}

# SKU Information
output "acr_sku" {
  description = "SKU of the Azure Container Registry"
  value       = azurerm_container_registry.acr.sku
}

# Georeplications
output "acr_georeplications" {
  description = "Georeplications of the ACR"
  value       = azurerm_container_registry.acr.georeplications
}

# Network Rule Set - COMMENTED OUT DUE TO SERVICE ENDPOINT ISSUE
# output "acr_network_rule_set" {
#   description = "Network rule set of the ACR"
#   value       = azurerm_container_registry.acr.network_rule_set
# }

# Retention and Trust Policies removed - these are separate resources

# Private Endpoint Information removed - use module/azure/private-endpoint instead

# Key Vault Integration
output "acr_key_vault_integration" {
  description = "ACR Key Vault integration information"
  value = var.enable_key_vault_integration ? {
    enabled                = var.enable_key_vault_integration
    key_vault_id          = var.key_vault_id
    secret_name           = var.key_vault_secret_name
    role_assignment_id    = azurerm_role_assignment.acr_keyvault_secrets_user[0].id
  } : null
}

# Tags
output "acr_tags" {
  description = "Tags applied to the ACR"
  value       = azurerm_container_registry.acr.tags
}
