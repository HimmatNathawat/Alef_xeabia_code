# Policy Configuration for mg-security
# All policies have been moved to mg-alef (rgms_alefeducation) root tenant
# This configuration is kept for reference but contains no active policy assignments

output "management_group_id" {
  description = "ID of the mg-security management group"
  value       = data.azurerm_management_group.security.id
}

output "note" {
  description = "Important notice about policy centralization"
  value       = "All policies are now managed at the root tenant level (mg-alef/rgms_alefeducation)"
}
