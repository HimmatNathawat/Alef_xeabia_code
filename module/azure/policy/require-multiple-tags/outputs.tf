# Outputs for Require Multiple Tags Policy Module

output "policy_definition_id" {
  description = "ID of the custom policy definition"
  value       = azurerm_policy_definition.required_multiple_tags.id
}

output "policy_assignment_id" {
  description = "ID of the policy assignment"
  value       = azurerm_management_group_policy_assignment.required_multiple_tags.id
}

output "policy_assignment_name" {
  description = "Name of the policy assignment"
  value       = azurerm_management_group_policy_assignment.required_multiple_tags.name
}
