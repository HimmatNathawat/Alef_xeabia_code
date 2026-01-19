# -------------------------------
# VNet Module Outputs
# -------------------------------
output "vnet_ibdaa_prod_id" {
  description = "The ID of the ibdaa Prod virtual network"
  value       = module.vnet.vnet_id
}

output "vnet_ibdaa_prod_name" {
  description = "The name of the ibdaa Prod virtual network"
  value       = module.vnet.vnet_name
}
