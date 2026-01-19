resource "azurerm_monitor_scheduled_query_rules_alert" "dns_failures" {
  name                = var.alert_name
  resource_group_name = var.resource_group_name
  location            = var.location
  description         = var.description
  severity            = var.severity
  enabled             = var.enabled
  data_source_id      = var.log_analytics_workspace_id
  frequency           = var.frequency_minutes
  time_window         = var.time_window_minutes

  query = <<-QUERY
    AzureDiagnostics
    | where Category == "DnsQueryLogs"
    | summarize Failures=countif(ResponseCode != "NOERROR"), Total=count()
    | extend FailureRate = Failures * 100 / Total
    | where FailureRate > ${var.failure_rate_threshold}
  QUERY

  trigger {
    operator  = "GreaterThan"
    threshold = 0
  }

  action {
    action_group = [var.action_group_id]
  }

  tags = var.tags
}
