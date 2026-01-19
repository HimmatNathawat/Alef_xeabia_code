output "vnet_id" {
  description = "The ID of the created Virtual Network"
  value       = module.vnet.vnet_id
}

output "vnet_name" {
  description = "The name of the created Virtual Network"
  value       = module.vnet.vnet_name
}

output "vnet_address_space" {
  description = "The address space of the created Virtual Network"
  value       = module.vnet.vnet_address_space
}
