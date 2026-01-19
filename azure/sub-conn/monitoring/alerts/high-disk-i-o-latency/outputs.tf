output "disk_latency_alert_id" {
  description = "The ID of the High Disk I/O Latency Alert"
  value       = module.disk_latency_alert.disk_latency_alert_id
}

output "disk_latency_alert_name" {
  description = "The name of the High Disk I/O Latency Alert"
  value       = module.disk_latency_alert.disk_latency_alert_name
}

output "disk_latency_alert_description" {
  description = "Description of the High Disk I/O Latency Alert"
  value       = module.disk_latency_alert.disk_latency_alert_description
}

output "disk_latency_alert_scope" {
  description = "Scope (Log Analytics workspace) for this alert"
  value       = module.disk_latency_alert.disk_latency_alert_scope
}
