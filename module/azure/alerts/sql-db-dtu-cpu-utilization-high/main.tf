resource "azurerm_monitor_scheduled_query_rules_alert_v2" "sql_high_dtu" {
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
      AzureMetrics
      | where ResourceProvider == "MICROSOFT.SQL"
      | where MetricName == "dtu_consumption_percent"
      | summarize AvgDTU = avg(Total) by ResourceId, bin(TimeGenerated, ${var.time_bin})
      | where AvgDTU > ${var.threshold}
    KQL

    time_aggregation_method = "Average"
    metric_measure_column   = "AvgDTU"
    operator                = var.operator
    threshold               = var.threshold
    resource_id_column      = "ResourceId"
  }

  action {
    action_groups = [var.action_group_id]
  }

  tags = var.tags
}
