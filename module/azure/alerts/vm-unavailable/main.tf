resource "azurerm_monitor_scheduled_query_rules_alert_v2" "vm_heartbeat" {
  name                = var.alert_name
  resource_group_name = var.resource_group_name
  location            = var.location
  description         = var.description
  severity            = var.severity
  enabled             = var.enabled
  scopes              = [var.log_analytics_workspace_id]
  evaluation_frequency = var.evaluation_frequency
  window_duration      = var.window_duration

  criteria {
    query = <<-KQL
      Heartbeat
      | summarize heartbeat_count = count() by Computer
    KQL

    metric_measure_column    = "heartbeat_count"
    time_aggregation_method  = "Maximum"
    operator                 = "LessThan"
    threshold                = 1
  }

  action {
    action_groups = [var.action_group_id]
  }

  tags = var.tags
}
