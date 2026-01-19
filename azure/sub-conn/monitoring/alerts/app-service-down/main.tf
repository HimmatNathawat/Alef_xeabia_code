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
# App Service Down Alert Module
# -----------------------------
module "appservice_down_log_alert" {
  source = "../../../../../module/azure/alerts/app-service-down"

  alert_name                 = "appservice-down-log-alert"
  resource_group_name        = data.azurerm_resource_group.rg_monitoring.name
  location                   = data.azurerm_resource_group.rg_monitoring.location
  description                = "Alert if App Service shows no activity"
  severity                   = 0
  enabled                    = true
  evaluation_frequency       = "PT5M"
  window_duration            = "PT10M"
  time_bin                    = "5m"
  threshold                  = 1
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