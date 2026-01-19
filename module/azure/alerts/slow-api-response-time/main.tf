# Module: API Slow Response Alert
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "api_response_time" {
  name                = var.alert_name
  resource_group_name = var.resource_group_name
  location            = var.location

  description          = var.description
  severity             = var.severity
  enabled              = var.enabled
  evaluation_frequency = var.evaluation_frequency
  window_duration      = var.window_duration
  
  scopes = [var.log_analytics_workspace_id]

  criteria {
    query = <<-KQL
      FunctionAppLogs
      | where Category startswith "Function." and Message startswith "Executed "
      | extend DurationMs = toint(extract(@"Duration=(\d+)", 1, Message))
      | where isnotempty(DurationMs)
      | summarize AvgDurationMs = avg(DurationMs) by bin(TimeGenerated, ${var.time_bin}), _ResourceId, FunctionName, AppName
      | where AvgDurationMs > ${var.threshold_ms}
    KQL

    time_aggregation_method = var.time_aggregation_method
    operator                = var.operator
    threshold               = var.threshold_ms
    metric_measure_column   = "AvgDurationMs"
  }

  action {
    action_groups = [var.action_group_id]
  }

  tags = var.tags
}
