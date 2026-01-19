########################################
# Outputs
########################################
output "workspace_id" {
  description = "The ID of the Databricks workspace"
  value       = azurerm_databricks_workspace.workspace.id
}

output "workspace_name" {
  description = "The name of the Databricks workspace"
  value       = azurerm_databricks_workspace.workspace.name
}

output "workspace_url" {
  description = "The URL endpoint of the Databricks workspace"
  value       = azurerm_databricks_workspace.workspace.workspace_url
}

output "workspace_managed_rg" {
  description = "The automatically created managed resource group by Databricks"
  value       = azurerm_databricks_workspace.workspace.managed_resource_group_name
}

output "diagnostic_setting_id" {
  description = "The ID of the diagnostic setting applied to the Databricks workspace"
  value       = azurerm_monitor_diagnostic_setting.databricks_diagnostics.id
}
