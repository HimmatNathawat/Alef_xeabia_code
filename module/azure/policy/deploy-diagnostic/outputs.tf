output "policy_assignment_id" {
  description = "ID of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.deploy_network_watcher_assignment.id
}

output "policy_assignment_name" {
  description = "Name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.deploy_network_watcher_assignment.name
}

output "policy_assignment_display_name" {
  description = "Display name of the created policy assignment"
  value       = azurerm_management_group_policy_assignment.deploy_network_watcher_assignment.display_name
}
