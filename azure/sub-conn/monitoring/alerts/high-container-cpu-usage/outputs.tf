# Outputs
output "aks_high_cpu_alert_id" {
  description = "The ID of the AKS Pod High CPU Alert"
  value       = module.pods_high_cpu_alert.pods_high_cpu_alert_id
}

output "aks_high_cpu_alert_name" {
  description = "The name of the AKS Pod High CPU Alert"
  value       = module.pods_high_cpu_alert.pods_high_cpu_alert_name
}

output "aks_high_cpu_alert_description" {
  description = "Description of the AKS Pod High CPU Alert"
  value       = module.pods_high_cpu_alert.pods_high_cpu_alert_description
}

output "aks_high_cpu_alert_scope" {
  description = "Scope (Log Analytics workspace) for this alert"
  value       = module.pods_high_cpu_alert.pods_high_cpu_alert_query
}
