# Existing Resource Group
data "azurerm_resource_group" "rg_monitoring" {
  name = "rg-monitoring"
}

# Existing Log Analytics Workspace
data "azurerm_log_analytics_workspace" "global_workspace" {
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

# Existing Action Group

data "azurerm_monitor_action_group" "slack_ag" {
  name                = "alert-action-group"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

module "waf_block_spike_alert" {
  source = "../../../../../module/azure/alerts/app-gateway-waf-block-spike"

  alert_name                 = "waf-block-spike-alert"
  resource_group_name        = data.azurerm_resource_group.rg_monitoring.name
  location                   = data.azurerm_resource_group.rg_monitoring.location
  description                = "Alert when WAF blocks spike"
  severity                   = 2             # P2 priority
  enabled                    = true
  frequency_minutes          = 5
  time_window_minutes        = 5
  threshold                  = 100           # >100 blocked requests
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
    ModifiedBy  = "Terraform"
  }
}
