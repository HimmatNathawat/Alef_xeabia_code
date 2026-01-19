# Azure WAF Policy Module Outputs

output "waf_policy_id" {
  description = "ID of the created WAF policy"
  value       = azurerm_web_application_firewall_policy.waf_policy.id
}

output "waf_policy_name" {
  description = "Name of the created WAF policy"
  value       = azurerm_web_application_firewall_policy.waf_policy.name
}

output "waf_policy_mode" {
  description = "Mode of the WAF policy"
  value       = azurerm_web_application_firewall_policy.waf_policy.policy_settings[0].mode
}

output "waf_policy_enabled" {
  description = "Whether the WAF policy is enabled"
  value       = azurerm_web_application_firewall_policy.waf_policy.policy_settings[0].enabled
}