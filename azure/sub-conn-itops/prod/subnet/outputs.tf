# Firewall External Subnet Outputs
output "sub_fw_ext_id" {
  description = "ID of the Firewall External subnet"
  value       = module.sub_fw_ext.subnet_id
}

output "sub_fw_ext_name" {
  description = "Name of the Firewall External subnet"
  value       = module.sub_fw_ext.subnet_name
}

# Firewall Internal Subnet Outputs
output "sub_fw_int_id" {
  description = "ID of the Firewall Internal subnet"
  value       = module.sub_fw_int.subnet_id
}

output "sub_fw_int_name" {
  description = "Name of the Firewall Internal subnet"
  value       = module.sub_fw_int.subnet_name
}

# App Gateway Subnet Outputs
output "sub_app_gw_id" {
  description = "ID of the App Gateway subnet"
  value       = module.sub_app_gw.subnet_id
}

output "sub_app_gw_name" {
  description = "Name of the App Gateway subnet"
  value       = module.sub_app_gw.subnet_name
}

# Load Balancer Subnet Outputs
output "sub_loadbalancer_id" {
  description = "ID of the Load Balancer subnet"
  value       = module.sub_loadbalancer.subnet_id
}

output "sub_loadbalancer_name" {
  description = "Name of the Load Balancer subnet"
  value       = module.sub_loadbalancer.subnet_name
}

# HA Sync Subnet Outputs
output "sub_ha_sync_id" {
  description = "ID of the HA Sync subnet"
  value       = module.sub_ha_sync.subnet_id
}

output "sub_ha_sync_name" {
  description = "Name of the HA Sync subnet"
  value       = module.sub_ha_sync.subnet_name
}

# HA Management Subnet Outputs
output "sub_ha_management_id" {
  description = "ID of the HA Management subnet"
  value       = module.sub_ha_management.subnet_id
}

output "sub_ha_management_name" {
  description = "Name of the HA Management subnet"
  value       = module.sub_ha_management.subnet_name
}

# Protected A Subnet Outputs
output "sub_protected_a_id" {
  description = "ID of the Protected A subnet"
  value       = module.sub_protected_a.subnet_id
}

output "sub_protected_a_name" {
  description = "Name of the Protected A subnet"
  value       = module.sub_protected_a.subnet_name
}