# Outputs for Allowed Locations Policy Module

output "policy_definition_id" {
  description = "ID of the allowed locations policy definition"
  value       = data.azurerm_policy_definition.allowed_locations.id
}

output "policy_assignment_id" {
  description = "ID of the policy assignment"
  value       = azurerm_management_group_policy_assignment.allowed_locations.id
}

output "policy_assignment_name" {
  description = "Name of the policy assignment"
  value       = azurerm_management_group_policy_assignment.allowed_locations.name
}
