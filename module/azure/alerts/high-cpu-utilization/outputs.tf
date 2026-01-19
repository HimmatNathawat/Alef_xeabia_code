output "high_cpu_alert_id" {
  description = "The ID of the High CPU Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.high_cpu.id
}

output "high_cpu_alert_name" {
  description = "The name of the High CPU Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.high_cpu.name
}

output "high_cpu_alert_description" {
  description = "Description of the High CPU Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.high_cpu.description
}

output "high_cpu_alert_threshold" {
  description = "The CPU threshold for the High CPU Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.high_cpu.criteria[0].threshold
}

output "high_cpu_alert_query" {
  description = "The KQL query used in the High CPU Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.high_cpu.criteria[0].query
}

output "high_cpu_alert_scope" {
  description = "The scope (Log Analytics workspace IDs) of the High CPU Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.high_cpu.scopes
}
