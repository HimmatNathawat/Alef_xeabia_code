# Consolidated outputs for all mg-alef policies

output "management_group_id" {
  description = "ID of the rgms_alefeducation management group"
  value       = data.azurerm_management_group.alef.id
}

output "management_group_name" {
  description = "Name of the rgms_alefeducation management group"
  value       = data.azurerm_management_group.alef.name
}

output "note" {
  description = "Important information about this policy configuration"
  value       = "This configuration manages 19 policies and 6 exemptions at the root tenant level. All child management groups inherit these policies automatically."
}
