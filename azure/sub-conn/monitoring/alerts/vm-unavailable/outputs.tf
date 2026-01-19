
# VM Heartbeat Alert Outputs

output "vm_heartbeat_alert_id" {
  description = "The ID of the VM Heartbeat Alert"
  value       = module.vm_heartbeat_alert.vm_heartbeat_alert_id
}

output "vm_heartbeat_alert_name" {
  description = "The name of the VM Heartbeat Alert"
  value       = module.vm_heartbeat_alert.vm_heartbeat_alert_name
}
