output "alert_id" {
  description = "The ID of the Network Outbound Traffic Spike Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert.network_outbound_spike.id
}

output "alert_name" {
  description = "The name of the Network Outbound Traffic Spike Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert.network_outbound_spike.name
}

output "alert_description" {
  description = "The description of the Network Outbound Traffic Spike Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert.network_outbound_spike.description
}
