output "vnet_id" {
  description = "The ID of the INA Firewall virtual network"
  value       = module.ina_fw_vnet.vnet_id
}

output "vnet_name" {
  description = "The name of the INA Firewall virtual network"
  value       = module.ina_fw_vnet.vnet_name
} 