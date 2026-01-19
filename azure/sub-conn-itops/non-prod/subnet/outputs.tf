# Firewall (External) subnet outputs
output "firewall_external_subnet_id" {
  description = "ID of the firewall external subnet"
  value       = module.itops_conn_nprod_firewall_external_subnet.subnet_id
}

output "firewall_external_subnet_name" {
  description = "Name of the firewall external subnet"
  value       = module.itops_conn_nprod_firewall_external_subnet.subnet_name
}

# Firewall (Internal) subnet outputs
output "firewall_internal_subnet_id" {
  description = "ID of the firewall internal subnet"
  value       = module.itops_conn_nprod_firewall_internal_subnet.subnet_id
}

output "firewall_internal_subnet_name" {
  description = "Name of the firewall internal subnet"
  value       = module.itops_conn_nprod_firewall_internal_subnet.subnet_name
}

# App Gateway subnet outputs
output "app_gateway_subnet_id" {
  description = "ID of the app gateway subnet"
  value       = module.itops_conn_nprod_app_gateway_subnet.subnet_id
}

output "app_gateway_subnet_name" {
  description = "Name of the app gateway subnet"
  value       = module.itops_conn_nprod_app_gateway_subnet.subnet_name
}

# Load Balancer subnet outputs
output "load_balancer_subnet_id" {
  description = "ID of the load balancer subnet"
  value       = module.itops_conn_nprod_load_balancer_subnet.subnet_id
}

output "load_balancer_subnet_name" {
  description = "Name of the load balancer subnet"
  value       = module.itops_conn_nprod_load_balancer_subnet.subnet_name
}

# HA Sync subnet outputs
output "ha_sync_subnet_id" {
  description = "ID of the HA sync subnet"
  value       = module.itops_conn_nprod_ha_sync_subnet.subnet_id
}

output "ha_sync_subnet_name" {
  description = "Name of the HA sync subnet"
  value       = module.itops_conn_nprod_ha_sync_subnet.subnet_name
}

# HA Management subnet outputs
output "ha_management_subnet_id" {
  description = "ID of the HA management subnet"
  value       = module.itops_conn_nprod_ha_management_subnet.subnet_id
}

output "ha_management_subnet_name" {
  description = "Name of the HA management subnet"
  value       = module.itops_conn_nprod_ha_management_subnet.subnet_name
}

# Protected A subnet outputs
output "protected_a_subnet_id" {
  description = "ID of the protected A subnet"
  value       = module.itops_conn_nprod_protected_a_subnet.subnet_id
}

output "protected_a_subnet_name" {
  description = "Name of the protected A subnet"
  value       = module.itops_conn_nprod_protected_a_subnet.subnet_name
}
