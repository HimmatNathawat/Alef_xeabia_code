# Outputs for SQL Database Advanced Threat Protection Policy Module

output "policy_definition_id" {
  description = "ID of the built-in policy definition"
  value       = "/providers/Microsoft.Authorization/policyDefinitions/80ed5239-4122-41ed-b54a-6f1fa7552816"
}

output "policy_assignment_id" {
  description = "ID of the policy assignment"
  value       = azurerm_management_group_policy_assignment.sql_database_advance_threat_protect.id
}

output "policy_assignment_name" {
  description = "Name of the policy assignment"
  value       = azurerm_management_group_policy_assignment.sql_database_advance_threat_protect.name
}
