resource "azurerm_monitor_scheduled_query_rules_alert_v2" "app_service_http5xx" {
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
      AppServiceHTTPLogs
      | summarize error_count = count() by bin(TimeGenerated, ${var.time_bin}), _ResourceId
    KQL

    time_aggregation_method = "Count"
    threshold               = var.threshold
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
