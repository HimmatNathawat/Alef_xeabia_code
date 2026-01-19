output "waf_policy_id" {
  description = "ID of the GCC Application Gateway WAF policy"
  value       = module.gcc_appgw_waf_policy.waf_policy_id
}

output "waf_policy_name" {
  description = "Name of the GCC Application Gateway WAF policy"
  value       = module.gcc_appgw_waf_policy.waf_policy_name
}

output "waf_policy_mode" {
  description = "Mode of the GCC Application Gateway WAF policy"
  value       = module.gcc_appgw_waf_policy.waf_policy_mode
}

output "waf_policy_enabled" {
  description = "Whether the GCC Application Gateway WAF policy is enabled"
  value       = module.gcc_appgw_waf_policy.waf_policy_enabled
}
