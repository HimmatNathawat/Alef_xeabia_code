output "vnet_id" {
  description = "ID of the created virtual network"
  value       = module.cx_non_prod_vnet.vnet_id
}

output "vnet_name" {
  description = "Name of the created virtual network"
  value       = module.cx_non_prod_vnet.vnet_name
}

output "vnet_address_space" {
  description = "Address space of the virtual network"
  value       = module.cx_non_prod_vnet.vnet_address_space
}

output "ddos_protection_plan_id" {
  description = "ID of the DDoS protection plan"
  value       = module.cx_non_prod_vnet.ddos_protection_plan_id
}

output "ddos_protection_enabled" {
  description = "Whether DDoS protection is enabled"
  value       = module.cx_non_prod_vnet.ddos_protection_enabled
}