output "id" {
  description = "The ID of the WAF Policy"
  value       = module.waf.waf_policy_id
}

output "waf_policy_id" {
  description = "The ID of the WAF Policy (alias for id)"
  value       = module.waf.waf_policy_id
}
