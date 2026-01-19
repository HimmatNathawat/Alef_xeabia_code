output "vm_memory_alert_id" {
  description = "The ID of the High Memory Usage Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.vm_memory.id
}

output "vm_memory_alert_name" {
  description = "The name of the High Memory Usage Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.vm_memory.name
}

output "vm_memory_alert_description" {
  description = "Description of the High Memory Usage Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.vm_memory.description
}

output "vm_memory_alert_scope" {
  description = "Scope (Log Analytics workspace) for this alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.vm_memory.scopes
}
