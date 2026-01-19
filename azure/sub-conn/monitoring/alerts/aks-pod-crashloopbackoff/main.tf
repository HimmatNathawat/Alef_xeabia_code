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
# Existing Action Group
data "azurerm_monitor_action_group" "slack_ag" {
  name                = "alert-action-group"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

# Module call: AKS Pod CrashLoopBackOff Alert
module "aks_pod_crashloop_alert" {
  source = "../../../../../module/azure/alerts/aks-pod-crashloopbackoff"

  alert_name                  = "aks-pod-crashloop-alert"
  resource_group_name         = data.azurerm_resource_group.rg_monitoring.name
  location                    = data.azurerm_resource_group.rg_monitoring.location
  description                 = "Alert when AKS pods enter CrashLoopBackOff"
  severity                    = 2
  enabled                     = true

  evaluation_frequency         = "PT5M"
  window_duration              = "PT15M"
  time_bin                     = "5m"
  restart_threshold            = 3
  time_aggregation_method      = "Count"
  operator                     = "GreaterThan"
  minimum_failing_periods      = 1
  number_of_evaluation_periods = 1

  # Reference existing resources
  log_analytics_workspace_id  = data.azurerm_log_analytics_workspace.global_workspace.id
  action_group_id             = data.azurerm_monitor_action_group.slack_ag.id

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
