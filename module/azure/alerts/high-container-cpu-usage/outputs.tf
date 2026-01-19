
output "pods_high_cpu_alert_id" {
  description = "The ID of the AKS Pods High CPU Scheduled Query Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.pods_high_cpu.id
}

output "pods_high_cpu_alert_name" {
  description = "The name of the AKS Pods High CPU Scheduled Query Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.pods_high_cpu.name
}

output "pods_high_cpu_alert_description" {
  description = "Description of the AKS Pods High CPU Scheduled Query Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.pods_high_cpu.description
}

output "pods_high_cpu_alert_query" {
  description = "The KQL query used in the scheduled query alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.pods_high_cpu.criteria[0].query
}
