# Front Door outputs
output "front_door_endpoint_hostname" {
  description = "The hostname of the Front Door endpoint"
  value       = module.frontdoor.front_door_hostname
}

output "front_door_profile_id" {
  description = "The ID of the Front Door profile"
  value       = module.frontdoor.front_door_profile_id
}

# Diagnostic Settings outputs
output "diagnostic_settings_enabled" {
  description = "Whether Front Door diagnostic settings are enabled"
  value       = module.frontdoor.diagnostic_settings_enabled
}

output "diagnostic_settings_id" {
  description = "ID of the Front Door diagnostic settings"
  value       = module.frontdoor.diagnostic_settings_id
}

output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics Workspace used for diagnostics"
  value       = data.azurerm_log_analytics_workspace.law_global.id
}
