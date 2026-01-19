

output "firewall_internal_subnet_id" {
  description = "The ID of the INA Firewall internal firewall subnet"
  value       = module.ina_fw_firewall_internal_subnet.subnet_id
}

output "firewall_external_subnet_id" {
  description = "The ID of the INA Firewall external firewall subnet"
  value       = module.ina_fw_firewall_external_subnet.subnet_id
} 