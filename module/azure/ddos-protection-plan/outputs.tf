output "ddos_protection_plan_id" {
  description = "The ID of the DDoS protection plan"
  value       = azurerm_network_ddos_protection_plan.this.id
}

output "ddos_protection_plan_name" {
  description = "The name of the DDoS protection plan"
  value       = azurerm_network_ddos_protection_plan.this.name
}

output "ddos_protection_plan_location" {
  description = "The location of the DDoS protection plan"
  value       = azurerm_network_ddos_protection_plan.this.location
}

output "ddos_protection_plan_resource_group_name" {
  description = "The resource group name of the DDoS protection plan"
  value       = azurerm_network_ddos_protection_plan.this.resource_group_name
}
