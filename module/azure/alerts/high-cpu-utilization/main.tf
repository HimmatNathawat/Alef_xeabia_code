resource "azurerm_monitor_scheduled_query_rules_alert_v2" "high_cpu" {
  name                 = var.alert_name
  resource_group_name  = var.monitoring_rg
  location             = var.monitoring_location
  description          = var.alert_description
  severity             = var.alert_severity
  enabled              = true
  scopes               = [var.log_analytics_id]
  evaluation_frequency = var.alert_frequency
  window_duration      = var.alert_window

  criteria {
    query = <<-KQL
      Perf
      | where ObjectName == "Processor"
      | where CounterName == "% Processor Time"
      | summarize AverageCPU = avg(CounterValue) by bin(TimeGenerated, 5m), Computer
      | where AverageCPU > ${var.alert_threshold}
    KQL

    time_aggregation_method = "Average"
    metric_measure_column   = "AverageCPU"
    operator                = "GreaterThan"
    threshold               = var.alert_threshold
  }

  action {
    action_groups = var.action_group_ids
  }

  tags = var.tags
}
