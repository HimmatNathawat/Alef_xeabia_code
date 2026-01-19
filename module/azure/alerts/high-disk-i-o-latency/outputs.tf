output "disk_latency_alert_id" {
  description = "The ID of the High Disk I/O Latency Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.disk_latency.id
}

output "disk_latency_alert_name" {
  description = "The name of the High Disk I/O Latency Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.disk_latency.name
}

output "disk_latency_alert_description" {
  description = "Description of the High Disk I/O Latency Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.disk_latency.description
}

output "disk_latency_alert_scope" {
  description = "Scope (Log Analytics workspace) for this alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.disk_latency.scopes
}
