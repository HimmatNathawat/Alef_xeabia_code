output "dns_failure_alert_id" {
  description = "ID of the DNS Query Failure Rate Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert.dns_failures.id
}

output "dns_failure_alert_name" {
  description = "Name of the DNS Query Failure Rate Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert.dns_failures.name
}

output "dns_failure_alert_description" {
  description = "Description of the DNS Query Failure Rate Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert.dns_failures.description
}

output "dns_failure_alert_scope" {
  description = "Scope (Log Analytics workspace) for this alert"
  value       = azurerm_monitor_scheduled_query_rules_alert.dns_failures.data_source_id
}
