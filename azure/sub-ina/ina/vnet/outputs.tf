output "vnet_id" {
  description = "The ID of the INA virtual network"
  value       = module.idn_vnet.vnet_id
}

output "vnet_name" {
  description = "The name of the INA virtual network"
  value       = module.idn_vnet.vnet_name
} 