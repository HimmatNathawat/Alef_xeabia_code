resource "azurerm_monitor_scheduled_query_rules_alert_v2" "aks_pod_crashloop" {
  name                = var.alert_name
  resource_group_name = var.resource_group_name
  location            = var.location
  description         = var.description
  severity            = var.severity
  enabled             = var.enabled
  evaluation_frequency = var.evaluation_frequency
  window_duration      = var.window_duration

  scopes = [var.log_analytics_workspace_id]

  criteria {
    query = <<-KQL
      KubePodInventory
      | where ContainerID != ""
      | where ContainerStatusReason == "CrashLoopBackOff"
      | summarize RestartCount = count() by Name, ContainerID, bin(TimeGenerated, 10m)
      | where RestartCount > 3
    KQL
    time_aggregation_method = "Count"
    threshold               = 0
    operator                = "GreaterThan"

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [var.action_group_id]
  }

  tags = var.tags
}
