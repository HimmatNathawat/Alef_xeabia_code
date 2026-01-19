output "security_policy_id" {
  description = "The ID of the Front Door security policy"
  value       = azurerm_cdn_frontdoor_security_policy.main.id
}

output "security_policy_name" {
  description = "The name of the Front Door security policy"
  value       = azurerm_cdn_frontdoor_security_policy.main.name
}
