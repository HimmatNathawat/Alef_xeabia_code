# Log Analytics Workspace Module Outputs

output "workspace_id" {
  description = "The ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.id
}

output "workspace_name" {
  description = "The name of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.name
}



output "workspace_primary_shared_key" {
  description = "The primary shared key of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.primary_shared_key
  sensitive   = true
}

output "workspace_secondary_shared_key" {
  description = "The secondary shared key of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.secondary_shared_key
  sensitive   = true
}

output "workspace_workspace_id" {
  description = "The workspace ID of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.workspace_id
}


output "workspace_location" {
  description = "The location of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.location
}

output "workspace_resource_group_name" {
  description = "The resource group name of the Log Analytics workspace"
  value       = azurerm_log_analytics_workspace.this.resource_group_name
}
