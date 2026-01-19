output "waf_policy_id" {
  description = "The ID of the Front Door WAF policy"
  value       = azurerm_cdn_frontdoor_firewall_policy.waf_policy.id
}

output "waf_policy_name" {
  description = "The name of the Front Door WAF policy"
  value       = azurerm_cdn_frontdoor_firewall_policy.waf_policy.name
}

output "waf_policy_mode" {
  description = "The mode of the Front Door WAF policy"
  value       = azurerm_cdn_frontdoor_firewall_policy.waf_policy.mode
}
