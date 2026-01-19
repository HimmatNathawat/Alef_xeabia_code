# Front Door Module Outputs

# Profile Information
output "front_door_profile_id" {
  description = "ID of the Front Door profile"
  value       = azurerm_cdn_frontdoor_profile.main.id
}

output "front_door_profile_name" {
  description = "Name of the Front Door profile"
  value       = azurerm_cdn_frontdoor_profile.main.name
}

# Endpoints Information
output "front_door_endpoints" {
  description = "Map of created Front Door endpoints"
  value = {
    for key, endpoint in azurerm_cdn_frontdoor_endpoint.main : key => {
      id        = endpoint.id
      name      = endpoint.name
      host_name = endpoint.host_name
    }
  }
}

# Origin Groups Information
output "origin_groups" {
  description = "Map of created origin groups"
  value = {
    for key, group in azurerm_cdn_frontdoor_origin_group.main : key => {
      id   = group.id
      name = group.name
    }
  }
}

# Origins Information
output "origins" {
  description = "Map of created origins"
  value = {
    for key, origin in azurerm_cdn_frontdoor_origin.main : key => {
      id   = origin.id
      name = origin.name
    }
  }
}

# Custom Domains Information
output "custom_domains" {
  description = "Map of created custom domains"
  value = {
    for key, domain in azurerm_cdn_frontdoor_custom_domain.main : key => {
      id        = domain.id
      name      = domain.name
      host_name = domain.host_name
    }
  }
}

# Routes Information
output "routes" {
  description = "Map of created routes"
  value = {
    for key, route in azurerm_cdn_frontdoor_route.main : key => {
      id   = route.id
      name = route.name
    }
  }
}

# Rule Sets Information
output "rule_sets" {
  description = "Map of created rule sets"
  value = {
    for key, rule_set in azurerm_cdn_frontdoor_rule_set.main : key => {
      id   = rule_set.id
      name = rule_set.name
    }
  }
}

# Security Policies Information
output "security_policies" {
  description = "Map of created security policies"
  value = {
    for key, policy in azurerm_cdn_frontdoor_security_policy.main : key => {
      id   = policy.id
      name = policy.name
    }
  }
}

# Front Door Hostname
output "front_door_hostname" {
  description = "Default Front Door hostname (first endpoint)"
  value       = length(azurerm_cdn_frontdoor_endpoint.main) > 0 ? values(azurerm_cdn_frontdoor_endpoint.main)[0].host_name : null
}

# Diagnostic Settings Information
output "diagnostic_settings_enabled" {
  description = "Whether diagnostic settings are enabled"
  value       = var.enable_diagnostic_settings
}

output "diagnostic_settings_id" {
  description = "ID of the diagnostic settings resource"
  value       = var.enable_diagnostic_settings && var.log_analytics_workspace_id != "" ? azurerm_monitor_diagnostic_setting.frontdoor[0].id : null
}
