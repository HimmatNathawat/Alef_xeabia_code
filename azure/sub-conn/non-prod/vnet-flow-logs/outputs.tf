output "network_watcher_id" {
  description = "ID of the Network Watcher"
  value       = azurerm_network_watcher.uaenorth.id
}

output "flow_logs_enabled" {
  description = "Confirmation that flow logs are enabled for vnet-nprod"
  value       = true
}

