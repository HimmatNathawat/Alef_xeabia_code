output "public_ip_address" {
  description = "Public IP address of the Application Gateway"
  value       = module.nprod_application_gateway.public_ip_address
}

output "public_ip_address_id" {
  description = "ID of the public IP address"
  value       = module.nprod_application_gateway.public_ip_address_id
}

output "application_gateway_id" {
  description = "ID of the Application Gateway"
  value       = module.nprod_application_gateway.application_gateway_id
}

output "application_gateway_name" {
  description = "Name of the Application Gateway"
  value       = module.nprod_application_gateway.application_gateway_name
}

output "private_ip_address" {
  description = "Private IP address of the Application Gateway"
  value       = module.nprod_application_gateway.private_ip_address
}

output "waf_policy_info" {
  description = "Information about the WAF policy attached to Application Gateway"
  value = {
    waf_policy_id   = module.appgw_waf_policy.waf_policy_id
    waf_policy_name = module.appgw_waf_policy.waf_policy_name
    waf_policy_mode = module.appgw_waf_policy.waf_policy_mode
    note            = "External WAF policy with custom rules (AFD header allow, deny all traffic)"
  }
} 