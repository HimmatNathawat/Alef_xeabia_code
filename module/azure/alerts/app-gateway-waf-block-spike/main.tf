resource "azurerm_monitor_scheduled_query_rules_alert" "waf_block_spike" {
  name                = var.alert_name
  resource_group_name = var.resource_group_name
  location            = var.location

  description = var.description
  enabled     = var.enabled
  severity    = var.severity
  frequency   = var.frequency_minutes
  time_window = var.time_window_minutes

  data_source_id = var.log_analytics_workspace_id
  query_type     = "ResultCount"

  query = <<-KQL
    AzureDiagnostics
    | where Category == "ApplicationGatewayFirewallLog"
    | where action_s == "Blocked"
    | summarize blocked_count = count() by bin(TimeGenerated, ${var.time_window_minutes}m), Resource, ResourceId, clientIp_s, ruleName_s
    | where blocked_count > ${var.threshold}
  KQL

  trigger {
    operator  = "GreaterThan"
    threshold = 0
  }

  action {
    action_group = [var.action_group_id]
  }

  tags = var.tags
}
