output "exemption_id" {
  description = "ID of the policy exemption"
  value       = azurerm_resource_group_policy_exemption.exemption.id
}

output "exemption_name" {
  description = "Name of the policy exemption"
  value       = azurerm_resource_group_policy_exemption.exemption.name
}

output "resource_group_id" {
  description = "Resource group ID where the exemption is applied"
  value       = data.azurerm_resource_group.target.id
}

