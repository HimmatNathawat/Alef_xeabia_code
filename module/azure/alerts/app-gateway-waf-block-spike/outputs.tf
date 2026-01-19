output "alert_id" {
  description = "The ID of the WAF block spike alert"
  value       = azurerm_monitor_scheduled_query_rules_alert.waf_block_spike.id
}

output "alert_name" {
  description = "The name of the WAF block spike alert"
  value       = azurerm_monitor_scheduled_query_rules_alert.waf_block_spike.name
}
