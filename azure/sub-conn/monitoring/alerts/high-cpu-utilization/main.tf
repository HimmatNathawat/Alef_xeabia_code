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
# High CPU Usage Alert Module
# ----------------------------
module "high_cpu_alert" {
  source = "../../../../../module/azure/alerts/high-cpu-utilization"

  alert_name            = "high-cpu-utilization-alert"
  monitoring_rg          = data.azurerm_resource_group.rg_monitoring.name
  monitoring_location    = data.azurerm_resource_group.rg_monitoring.location
  alert_description      = "Alert when VM or AKS node CPU exceeds threshold"
  alert_severity         = 2
  log_analytics_id       = data.azurerm_log_analytics_workspace.global_workspace.id
  alert_frequency        = "PT5M"
  alert_window           = "PT5M"
  alert_threshold        = 85
  action_group_ids       = [data.azurerm_monitor_action_group.slack_ag.id]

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
