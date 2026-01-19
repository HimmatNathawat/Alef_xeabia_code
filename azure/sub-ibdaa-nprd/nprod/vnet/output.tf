# -------------------------------
# VNet Module Outputs
# -------------------------------
output "vnet_ibdaa_nprod_id" {
  description = "The ID of the ibdaa NProd virtual network"
  value       = module.vnet.vnet_id
}

output "vnet_ibdaa_nprod_name" {
  description = "The name of the ibdaa NProd virtual network"
  value       = module.vnet.vnet_name
}
