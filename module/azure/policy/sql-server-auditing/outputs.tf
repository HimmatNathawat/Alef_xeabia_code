# Outputs for SQL Server Auditing Policy Module

output "policy_definition_id" {
  description = "ID of the built-in policy definition"
  value       = "/providers/Microsoft.Authorization/policyDefinitions/f4c68484-132f-41f9-9b6d-3e4b1cb55036"
}

output "policy_assignment_id" {
  description = "ID of the policy assignment"
  value       = azurerm_management_group_policy_assignment.sql_server_auditing.id
}

output "policy_assignment_name" {
  description = "Name of the policy assignment"
  value       = azurerm_management_group_policy_assignment.sql_server_auditing.name
}
