output "network_watcher_ids" {
  description = "Map of regions to Network Watcher IDs"
  value       = { for k, v in data.azurerm_network_watcher.watcher : k => v.id }
}

output "flow_log_ids" {
  description = "Map of VNet names to flow log IDs"
  value       = { for k, v in azurerm_network_watcher_flow_log.vnet_flow_logs : k => v.id }
}
