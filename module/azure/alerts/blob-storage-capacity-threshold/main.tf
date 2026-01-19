resource "azurerm_monitor_scheduled_query_rules_alert_v2" "blob_capacity" {
  name                 = var.alert_name
  resource_group_name  = var.resource_group_name
  location             = var.location
  description          = var.description
  severity             = var.severity
  enabled              = var.enabled
  evaluation_frequency = var.evaluation_frequency
  window_duration      = var.window_duration

  scopes = [var.log_analytics_workspace_id]

  criteria {
    query = <<-KQL
      AzureMetrics
      | where ResourceProvider == "MICROSOFT.STORAGE"
      | where MetricName == "UsedCapacity"
      | summarize AvgUsed = avg(Total) by ResourceId, bin(TimeGenerated, ${var.time_bin})
      | where AvgUsed > (${var.capacity_threshold_percent} * ${var.total_capacity_bytes} / 100)
    KQL

    time_aggregation_method = "Average"
    operator                = "GreaterThan"
    threshold               = 0
    resource_id_column      = "ResourceId"
    metric_measure_column   = "AvgUsed"
  }

  action {
    action_groups = [var.action_group_id]
  }

  tags = var.tags
}
