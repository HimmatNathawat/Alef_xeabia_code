# ============================================================
# WAF Policy Outputs
# ============================================================

output "waf_policy_ids" {
  description = "WAF policy IDs"
  value = {
    gcc     = module.waf_policy.waf_policy_id
    schools = module.waf_policy_for_schools.waf_policy_id
  }
}

output "waf_policy_names" {
  description = "WAF policy names"
  value = {
    gcc     = module.waf_policy.waf_policy_name
    schools = module.waf_policy_for_schools.waf_policy_name
  }
}

output "waf_policy_modes" {
  description = "WAF policy modes"
  value = {
    gcc     = module.waf_policy.waf_policy_mode
    schools = module.waf_policy_for_schools.waf_policy_mode
  }
}
