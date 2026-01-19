output "policy_assignment_id" {
  description = "ID of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.vm_backup_audit.id
}

output "policy_assignment_name" {
  description = "Name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.vm_backup_audit.name
}

output "policy_assignment_display_name" {
  description = "Display name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.vm_backup_audit.display_name
}
