# ----------------------------
# Module outputs
# ----------------------------
output "network_outbound_spike_alert_id" {
  description = "The ID of the Network Outbound Traffic Spike Alert"
  value       = module.network_outbound_spike_alert.alert_id
}

output "network_outbound_spike_alert_name" {
  description = "The name of the Network Outbound Traffic Spike Alert"
  value       = module.network_outbound_spike_alert.alert_name
}

output "network_outbound_spike_alert_description" {
  description = "Description of the Network Outbound Traffic Spike Alert"
  value       = module.network_outbound_spike_alert.alert_description
}
