output "resource_group_id" {
  description = "The ID of the INA Firewall resource group"
  value       = module.ina_fw_rg.resource_group_id
}

output "resource_group_name" {
  description = "The name of the INA Firewall resource group"
  value       = module.ina_fw_rg.resource_group_name
} 