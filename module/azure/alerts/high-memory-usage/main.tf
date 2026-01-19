resource "azurerm_monitor_scheduled_query_rules_alert_v2" "vm_memory" {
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
      Perf
      | where ObjectName == "Memory" and CounterName == "% Committed Bytes In Use"
      | summarize AvgMemory = avg(CounterValue) by Computer, _ResourceId, bin(TimeGenerated, ${var.time_bin})
      | where AvgMemory > ${var.threshold}
    KQL
    time_aggregation_method = var.time_aggregation_method
    metric_measure_column   = "AvgMemory"
    operator                = var.operator
    threshold               = var.threshold
  }

  action {
    action_groups = [var.action_group_id]
  }

  tags = var.tags
}