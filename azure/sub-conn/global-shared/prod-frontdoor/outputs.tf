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

output "diagnostic_settings_id" {
  description = "ID of the Front Door diagnostic settings"
  value       = module.frontdoor.diagnostic_settings_id
}



# Note: Application Gateway outputs removed since the module is no longer used
