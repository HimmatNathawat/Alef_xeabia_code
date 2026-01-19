# ======================
# Subnet Outputs
# ======================

output "loadbalancer_subnet_id" {
  description = "The ID of the Load Balancer subnet"
  value       = module.prod_loadbalancer_subnet.subnet_id
}

output "loadbalancer_subnet_name" {
  description = "The name of the Load Balancer subnet"
  value       = module.prod_loadbalancer_subnet.subnet_name
}

output "external_firewall_subnet_id" {
  description = "The ID of the External Firewall subnet"
  value       = module.prod_external_firewall_subnet.subnet_id
}

output "external_firewall_subnet_name" {
  description = "The name of the External Firewall subnet"
  value       = module.prod_external_firewall_subnet.subnet_name
}

output "internal_firewall_subnet_id" {
  description = "The ID of the Internal Firewall subnet"
  value       = module.prod_internal_firewall_subnet.subnet_id
}

output "internal_firewall_subnet_name" {
  description = "The name of the Internal Firewall subnet"
  value       = module.prod_internal_firewall_subnet.subnet_name
}

output "firewall_ha_sync_subnet_id" {
  description = "The ID of the Firewall HA Sync subnet"
  value       = module.prod_firewall_ha_sync_subnet.subnet_id
}

output "firewall_ha_sync_subnet_name" {
  description = "The name of the Firewall HA Sync subnet"
  value       = module.prod_firewall_ha_sync_subnet.subnet_name
}

output "firewall_ha_management_subnet_id" {
  description = "The ID of the Firewall HA Management subnet"
  value       = module.prod_firewall_ha_management_subnet.subnet_id
}

output "firewall_ha_management_subnet_name" {
  description = "The name of the Firewall HA Management subnet"
  value       = module.prod_firewall_ha_management_subnet.subnet_name
}

output "app_gateway_subnet_id" {
  description = "The ID of the Application Gateway subnet"
  value       = module.prod_app_gateway_subnet.subnet_id
}

output "app_gateway_subnet_name" {
  description = "The name of the Application Gateway subnet"
  value       = module.prod_app_gateway_subnet.subnet_name
}

output "iaas_subnet_id" {
  description = "The ID of the IaaS subnet"
  value       = module.prod_iaas_subnet.subnet_id
}

output "iaas_subnet_name" {
  description = "The name of the IaaS subnet"
  value       = module.prod_iaas_subnet.subnet_name
}

output "protected_a_subnet_id" {
  description = "The ID of the Protected A subnet"
  value       = module.prod_protected_A_subnet.subnet_id
}

output "protected_a_subnet_name" {
  description = "The name of the Protected A subnet"
  value       = module.prod_protected_A_subnet.subnet_name
}

# ======================
# Routing Classification
# ======================

output "subnets_with_fortigate_routing" {
  description = "Subnets that route traffic through FortiGate (route table attached)"
  value = [
    "sub-iaas",        # IaaS subnet (has route association)
    "sub-fw-int"       # Internal firewall subnet (FortiGate internal routing)
  ]
}

output "subnets_without_fortigate_routing" {
  description = "Subnets that do NOT route through FortiGate (no route table attached)"
  value = [
    "sub-fw-ext",           # External firewall subnet
    "sub-fw-ha-sync",       # HA sync subnet
    "sub-fw-ha-management", # HA management subnet
    "sub-loadbalancer",     # Load balancer subnet
    "sub-app-gw",           # Application Gateway subnet
    "sub-protected-A"       # Protected A subnet
  ]
}
