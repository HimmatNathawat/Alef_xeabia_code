# User Assigned Managed Identity Module Outputs

output "identity_id" {
  description = "The ID of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.id
}

output "identity_principal_id" {
  description = "The Principal ID of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.principal_id
}

output "identity_client_id" {
  description = "The Client ID of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.client_id
}

output "identity_tenant_id" {
  description = "The Tenant ID of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.tenant_id
}

output "identity_name" {
  description = "The name of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.name
}

output "identity_resource_group_name" {
  description = "The resource group name of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.resource_group_name
}

output "identity_location" {
  description = "The location of the User Assigned Managed Identity"
  value       = azurerm_user_assigned_identity.this.location
}
