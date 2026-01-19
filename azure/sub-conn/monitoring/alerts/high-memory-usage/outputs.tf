output "vm_memory_alert_id" {
  description = "The ID of the High Memory Usage Alert"
  value       = module.vm_memory_alert.vm_memory_alert_id
}

output "vm_memory_alert_name" {
  description = "The name of the High Memory Usage Alert"
  value       = module.vm_memory_alert.vm_memory_alert_name
}

output "vm_memory_alert_description" {
  description = "Description of the High Memory Usage Alert"
  value       = module.vm_memory_alert.vm_memory_alert_description
}

output "vm_memory_alert_scope" {
  description = "Scope (Log Analytics workspace) for this alert"
  value       = module.vm_memory_alert.vm_memory_alert_scope
}
