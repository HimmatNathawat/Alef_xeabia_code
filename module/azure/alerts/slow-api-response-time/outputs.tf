output "alert_id" {
  description = "API response time alert resource ID"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.api_response_time.id
}

output "alert_name" {
  description = "API response time alert name"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.api_response_time.name
}   