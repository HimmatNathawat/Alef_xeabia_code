output "vm_heartbeat_alert_id" {
  description = "The ID of the VM Heartbeat Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.vm_heartbeat.id
}

output "vm_heartbeat_alert_name" {
  description = "The name of the VM Heartbeat Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.vm_heartbeat.name
}
