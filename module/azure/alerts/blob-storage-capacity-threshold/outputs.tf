output "blob_capacity_alert_id" {
  description = "ID of the Blob Storage Capacity Log Analytics Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.blob_capacity.id
}

output "blob_capacity_alert_name" {
  description = "Name of the Blob Storage Capacity Log Analytics Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.blob_capacity.name
}

output "blob_capacity_alert_description" {
  description = "Description of the Blob Storage Capacity Log Analytics Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.blob_capacity.description
}

output "blob_capacity_alert_scope" {
  description = "Scope (Log Analytics workspace) for this alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.blob_capacity.scopes
}
