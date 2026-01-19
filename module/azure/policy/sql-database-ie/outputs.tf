# Outputs for SQL Database IE Policy Module

output "policy_definition_id" {
  description = "ID of the built-in policy definition"
  value       = "/providers/Microsoft.Authorization/policyDefinitions/3a58212a-c829-4f13-9872-6371df2fd0b4"
}

output "policy_assignment_id" {
  description = "ID of the policy assignment"
  value       = azurerm_management_group_policy_assignment.sql_database_ie.id
}

output "policy_assignment_name" {
  description = "Name of the policy assignment"
  value       = azurerm_management_group_policy_assignment.sql_database_ie.name
}
