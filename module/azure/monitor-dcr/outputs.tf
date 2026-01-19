output "data_collection_rule_id" {
  description = "ID of the created Data Collection Rule"
  value       = azurerm_monitor_data_collection_rule.this.id
}

output "association_id" {
  description = "ID of the DCR association"
  value       = var.create_association ? azurerm_monitor_data_collection_rule_association.this[0].id : null
}

