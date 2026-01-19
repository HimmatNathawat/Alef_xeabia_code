output "policy_definition_id" {
  description = "ID of the created policy definition"
  value       = azurerm_policy_definition.deny_subscription_creation.id
}

output "policy_definition_name" {
  description = "Name of the created policy definition"
  value       = azurerm_policy_definition.deny_subscription_creation.name
}

output "policy_assignment_id" {
  description = "ID of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.deny_subscription_creation.id
}

output "policy_assignment_name" {
  description = "Name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.deny_subscription_creation.name
}

output "policy_assignment_display_name" {
  description = "Display name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.deny_subscription_creation.display_name
}

