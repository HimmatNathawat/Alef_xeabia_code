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


module "dns_query_failure_alert" {
  source = "../../../../../module/azure/alerts/dns-query-failure-rate"

  alert_name                 = "dns-query-failure-alert"
  resource_group_name        = data.azurerm_resource_group.rg_monitoring.name
  location                   = data.azurerm_resource_group.rg_monitoring.location
  description                = "Alert when DNS query failure rate exceeds 5%"
  severity                   = 3
  enabled                    = true
  frequency_minutes          = 5
  time_window_minutes        = 5
  failure_rate_threshold     = 5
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
