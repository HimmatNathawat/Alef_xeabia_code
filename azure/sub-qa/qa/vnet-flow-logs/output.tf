output "flow_log_ids" {
  description = "Map of VNet names to flow log IDs"
  value       = module.vnet_flow_logs.flow_log_ids
}

output "network_watcher_ids" {
  description = "Map of regions to Network Watcher IDs"
  value       = module.vnet_flow_logs.network_watcher_ids
}
