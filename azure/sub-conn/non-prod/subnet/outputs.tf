output "internal_firewall_subnet_id" {
  description = "The ID of the internal firewall subnet"
  value       = module.nprod_internal_firewall_subnet.subnet_id
}

output "internal_firewall_subnet_name" {
  description = "The name of the internal firewall subnet"
  value       = module.nprod_internal_firewall_subnet.subnet_name
}

output "external_firewall_subnet_id" {
  description = "The ID of the external firewall subnet"
  value       = module.nprod_external_firewall_subnet.subnet_id
}

output "external_firewall_subnet_name" {
  description = "The name of the external firewall subnet"
  value       = module.nprod_external_firewall_subnet.subnet_name
}

output "app_gateway_subnet_id" {
  description = "The ID of the application gateway subnet"
  value       = module.nprod_app_gateway_subnet.subnet_id
}

output "app_gateway_subnet_name" {
  description = "The name of the application gateway subnet"
  value       = module.nprod_app_gateway_subnet.subnet_name
}

output "protected_A_subnet_id" {
  description = "The ID of the protected A subnet"
  value       = module.nprod_protected_A_subnet.subnet_id
}

output "protected_A_subnet_name" {
  description = "The name of the protected A subnet"
  value       = module.nprod_protected_A_subnet.subnet_name
}

output "availability_subnet_id" {
  description = "The ID of the availability subnet"
  value       = module.nprod_availability_subnet.subnet_id
}

output "availability_subnet_name" {
  description = "The name of the availability subnet"
  value       = module.nprod_availability_subnet.subnet_name
}

output "firewall_ha_sync_subnet_id" {
  description = "The ID of the firewall HA sync subnet"
  value       = module.nprod_firewall_ha_sync_subnet.subnet_id
}

output "firewall_ha_sync_subnet_name" {
  description = "The name of the firewall HA sync subnet"
  value       = module.nprod_firewall_ha_sync_subnet.subnet_name
}

output "firewall_ha_management_subnet_id" {
  description = "The ID of the firewall HA management subnet"
  value       = module.nprod_firewall_ha_management_subnet.subnet_id
}

output "firewall_ha_management_subnet_name" {
  description = "The name of the firewall HA management subnet"
  value       = module.nprod_firewall_ha_management_subnet.subnet_name
}

output "iaas_subnet_id" {
  description = "The ID of the IaaS subnet"
  value       = module.nprod_iaas_subnet.subnet_id
}

output "iaas_subnet_name" {
  description = "The name of the IaaS subnet"
  value       = module.nprod_iaas_subnet.subnet_name
}

output "loadbalancer_subnet_id" {
  description = "The ID of the load balancer subnet"
  value       = module.nprod_loadbalancer_subnet.subnet_id
}

output "loadbalancer_subnet_name" {
  description = "The name of the load balancer subnet"
  value       = module.nprod_loadbalancer_subnet.subnet_name
} 

output "subnets_without_fortigate_routing" {
  description = "Subnets that route traffic through FortiGate (have route table attached via modules)"
  value = [
    "sub-fw-ext",      # External firewall subnet     
    "sub-availability", # Availability subnet
    "sub-fw-ha-sync",  # HA sync subnet
    "sub-fw-ha-management", # HA management subnet
    "sub-iaas",        # IaaS subnet
    "sub-loadbalancer" # Load balancer subnet
  ]
}

output "subnets_with_fortigate_routing" {
  description = "Subnets that do NOT route through FortiGate (no route table attached)"
  value = [
    "sub-fw-int",      # Internal firewall subnet (already has route table from FortiGate module)
    "sub-protected-a"  # Protected A subnet (jump box - intentionally excluded)
  ]
}
 