# ----------------------------
# Existing Resources
# ----------------------------

# Resource Group
data "azurerm_resource_group" "rg_monitoring" {
  name = "rg-monitoring"
}

# Log Analytics Workspace
data "azurerm_log_analytics_workspace" "global_workspace" {
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

# Action Group
data "azurerm_monitor_action_group" "slack_ag" {
  name                = "alert-action-group"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

# ----------------------------
# Module Call: API Slow Response Alert
# ----------------------------
module "api_slow_response_alert" {
  source = "../../../../../module/azure/alerts/slow-api-response-time"

  alert_name                 = "api-slow-response-alert"
  resource_group_name        = data.azurerm_resource_group.rg_monitoring.name
  location                   = data.azurerm_resource_group.rg_monitoring.location
  description                = "Alert when API response exceeds threshold"
  severity                   = 2
  enabled                    = true

  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id
  action_group_id            = data.azurerm_monitor_action_group.slack_ag.id

  evaluation_frequency       = "PT5M"    # every 5 minutes
  window_duration            = "PT15M"   # 15-minute lookback
  time_bin                   = "5m"
  threshold_ms               = 2000      # 2 seconds
  time_aggregation_method    = "Average"
  operator                   = "GreaterThan"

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
