data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

# Data source to reference the Log Analytics Workspace
data "azurerm_log_analytics_workspace" "law_global" {
  name                = var.log_analytics_workspace_name
  resource_group_name = var.monitoring_resource_group_name
}
