resource "azurerm_monitor_scheduled_query_rules_alert_v2" "pods_high_cpu" {
  name                 = var.alert_name
  resource_group_name  = var.monitoring_rg
  location             = var.monitoring_location
  enabled              = true
  description          = var.alert_description
  severity             = var.alert_severity
  scopes               = [var.log_analytics_id]
  evaluation_frequency = var.alert_frequency
  window_duration      = var.alert_window
  tags                 = var.tags

  criteria {
    query = <<-KQL
        InsightsMetrics
        | where Namespace == "container.azm.ms" and Name == "cpuUsageNanoCores"
        | extend UsagePercent = Val * 100 / 1000000000
        | summarize AvgUsage = avg(UsagePercent) by bin(TimeGenerated, 5m)
        | where AvgUsage > 90
    KQL

    time_aggregation_method = "Maximum"
    operator                = "GreaterThan"
    threshold               = 0
    metric_measure_column   = "AvgUsage"
  }

  action {
    action_groups = var.action_group_id
  }
}
