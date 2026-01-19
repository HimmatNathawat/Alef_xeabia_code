output "high_cpu_alert_id" {
  description = "The ID of the High CPU Usage Alert"
  value       = module.high_cpu_alert.high_cpu_alert_id
}

output "high_cpu_alert_name" {
  description = "The name of the High CPU Usage Alert"
  value       = module.high_cpu_alert.high_cpu_alert_name
}

output "high_cpu_alert_description" {
  description = "Description of the High CPU Usage Alert"
  value       = module.high_cpu_alert.high_cpu_alert_description
}

output "high_cpu_alert_threshold" {
  description = "The CPU threshold for the High CPU Usage Alert"
  value       = module.high_cpu_alert.high_cpu_alert_threshold
}

output "high_cpu_alert_query" {
  description = "The KQL query used in the High CPU Usage Alert"
  value       = module.high_cpu_alert.high_cpu_alert_query
}

output "high_cpu_alert_scope" {
  description = "Scope (Log Analytics workspace) for this alert"
  value       = module.high_cpu_alert.high_cpu_alert_scope
}
