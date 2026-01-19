resource "azurerm_monitor_scheduled_query_rules_alert_v2" "disk_latency" {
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
      Perf
      | where ObjectName == "LogicalDisk"
      | where CounterName == "Avg. Disk sec/Read" or CounterName == "Avg. Disk sec/Write"
      | extend LatencyMs = CounterValue * 1000
      | summarize AvgLatency = avg(LatencyMs) by bin(TimeGenerated, ${var.time_bin}), Computer, InstanceName
      | where AvgLatency > ${var.threshold_ms}
    KQL

    time_aggregation_method = var.time_aggregation_method
    operator                = var.operator
    threshold               = var.threshold_ms
    metric_measure_column   = "AvgLatency"

    failing_periods {
      number_of_evaluation_periods             = var.number_of_evaluation_periods
      minimum_failing_periods_to_trigger_alert = var.minimum_failing_periods
    }
  }

  action {
    action_groups = [var.action_group_id]
  }

  tags = var.tags
}
