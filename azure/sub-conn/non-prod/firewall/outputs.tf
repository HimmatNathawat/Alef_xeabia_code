output "firewall_ids" {
  description = "IDs of the non-production firewall VMs"
  value       = module.nprod_fortinet_firewalls.firewall_ids
}

output "firewall_names" {
  description = "Names of the non-production firewall VMs"
  value       = module.nprod_fortinet_firewalls.firewall_names
}

output "external_public_ips" {
  description = "External public IP addresses of the firewalls (disabled - using ELB only)"
  value       = module.nprod_fortinet_firewalls.external_public_ips
}

output "management_public_ips" {
  description = "Management public IP addresses for FortiGate instances"
  value       = module.nprod_fortinet_firewalls.management_public_ips
}

output "external_private_ips" {
  description = "External private IP addresses of the firewalls"
  value       = module.nprod_fortinet_firewalls.external_private_ips
}

output "internal_private_ips" {
  description = "Internal private IP addresses of the firewalls"
  value       = module.nprod_fortinet_firewalls.internal_private_ips
}

output "ha_private_ips" {
  description = "HA private IP addresses of the firewalls"
  value       = module.nprod_fortinet_firewalls.ha_private_ips
}

output "external_load_balancer_id" {
  description = "External load balancer ID for the firewalls"
  value       = module.nprod_fortinet_firewalls.external_load_balancer_id
}

output "internal_load_balancer_id" {
  description = "Internal load balancer ID for the firewalls"
  value       = module.nprod_fortinet_firewalls.internal_load_balancer_id
}

output "external_load_balancer_frontend_ip" {
  description = "External load balancer frontend public IP address"
  value       = module.nprod_fortinet_firewalls.external_load_balancer_frontend_ip
}

output "internal_load_balancer_frontend_ip" {
  description = "Internal load balancer frontend private IP address"
  value       = module.nprod_fortinet_firewalls.internal_load_balancer_frontend_ip
}

output "external_load_balancer_name" {
  description = "External load balancer name"
  value       = module.nprod_fortinet_firewalls.external_load_balancer_name
}

output "internal_load_balancer_name" {
  description = "Internal load balancer name"
  value       = module.nprod_fortinet_firewalls.internal_load_balancer_name
}

output "accelerated_networking_enabled" {
  description = "Whether accelerated networking is enabled on all network interfaces"
  value       = module.nprod_fortinet_firewalls.accelerated_networking_enabled
}

output "network_interfaces_with_accelerated_networking" {
  description = "List of network interfaces with accelerated networking enabled"
  value       = module.nprod_fortinet_firewalls.network_interfaces_with_accelerated_networking
}



# NSG Outputs
output "external_nsg_id" {
  description = "ID of the external subnet NSG"
  value       = module.fortinet_external_nsg.nsg_id
}

output "internal_nsg_id" {
  description = "ID of the internal subnet NSG"
  value       = module.fortinet_internal_nsg.nsg_id
}

output "ha_management_nsg_id" {
  description = "ID of the HA management subnet NSG"
  value       = module.fortinet_ha_management_nsg.nsg_id
}

output "nsg_names" {
  description = "Names of all NSGs created for Fortinet firewall"
  value = {
    external = module.fortinet_external_nsg.nsg_name
    internal = module.fortinet_internal_nsg.nsg_name
    ha_management = module.fortinet_ha_management_nsg.nsg_name
  }
}
