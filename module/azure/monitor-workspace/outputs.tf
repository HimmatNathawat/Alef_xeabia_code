output "id" {
  description = "The ID of the Azure Monitor workspace"
  value       = local.workspace_id
}

output "name" {
  description = "The name of the Azure Monitor workspace"
  value       = local.workspace_name
}

output "data_collection_endpoint_ids" {
  description = "Map of DCE IDs keyed by var.data_collection_endpoints keys"
  value       = { for k, v in azurerm_monitor_data_collection_endpoint.dce : k => v.id }
}

output "data_collection_rule_ids" {
  description = "Map of DCR IDs keyed by var.data_collection_rules keys"
  value       = { for k, v in azurerm_monitor_data_collection_rule.dcr : k => v.id }
}

output "managed_grafana_endpoint" {
  description = "Managed Grafana endpoint when enabled"
  value       = one(try(azurerm_dashboard_grafana.this[*].endpoint, []))
}
