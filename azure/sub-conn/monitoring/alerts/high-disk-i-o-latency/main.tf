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

# ----------------------------
# VM Disk I/O Latency Alert
# ----------------------------
module "disk_latency_alert" {
  source = "../../../../../module/azure/alerts/high-disk-i-o-latency"

  alert_name                 = "high-disk-latency-alert"
  resource_group_name        = data.azurerm_resource_group.rg_monitoring.name
  location                   = data.azurerm_resource_group.rg_monitoring.location
  description                = "Alert when VM/AKS disk I/O latency exceeds threshold"
  severity                   = 2
  enabled                    = true

  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id
  action_group_id            = data.azurerm_monitor_action_group.slack_ag.id

  evaluation_frequency       = "PT5M"
  window_duration            = "PT5M"
  time_bin                   = "5m"
  threshold_ms               = 20
  time_aggregation_method    = "Average"
  operator                   = "GreaterThan"
  number_of_evaluation_periods = 1
  minimum_failing_periods      = 1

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
