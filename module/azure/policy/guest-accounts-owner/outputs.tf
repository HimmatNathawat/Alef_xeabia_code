output "policy_assignment_id" {
  description = "ID of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.guest_accounts_owner_removed.id
}

output "policy_assignment_name" {
  description = "Name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.guest_accounts_owner_removed.name
}

output "policy_assignment_display_name" {
  description = "Display name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.guest_accounts_owner_removed.display_name
}
