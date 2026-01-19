output "policy_assignment_id" {
  description = "ID of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.storage_disable_public_access_modify.id
}

output "policy_assignment_name" {
  description = "Name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.storage_disable_public_access_modify.name
}

output "policy_assignment_display_name" {
  description = "Display name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.storage_disable_public_access_modify.display_name
}
