# -----------------------------
# Existing Resource Group
# -----------------------------
data "azurerm_resource_group" "rg_monitoring" {
  name = "rg-monitoring"
}

# -----------------------------
# Existing Log Analytics Workspace
# -----------------------------
data "azurerm_log_analytics_workspace" "global_workspace" {
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

# -----------------------------
# Existing Action Group
# -----------------------------
data "azurerm_monitor_action_group" "slack_ag" {
  name                = "alert-action-group"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

# -----------------------------
# App Service HTTP 5xx Errors Alert Module
# -----------------------------
module "app_service_http5xx_alert" {
  source = "../../../../../module/azure/alerts/app-service-http"

  alert_name                 = "app-service-http5xx-log-alert"
  resource_group_name        = data.azurerm_resource_group.rg_monitoring.name
  location                   = data.azurerm_resource_group.rg_monitoring.location
  description                = "Alert for App Service / Function HTTP 5xx errors (>10 in 5m)"
  severity                   = 2
  enabled                    = true
  evaluation_frequency       = "PT5M"
  window_duration            = "PT5M"
  kql_window_duration        = "5m"
  time_bin                    = "5m"
  threshold                  = 10
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id
  action_group_id            = data.azurerm_monitor_action_group.slack_ag.id

  tags = {
    Purpose     = "global-monitoring"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Global"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Medium"
    Component   = "alerts"
    ModifiedBy  = "OpenTofu"
  }
}
