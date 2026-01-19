output "alert_id" {
  description = "AKS pod crashloop alert resource ID"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.aks_pod_crashloop.id
}

output "alert_name" {
  description = "AKS pod crashloop alert name"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.aks_pod_crashloop.name
}