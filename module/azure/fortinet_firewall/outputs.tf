output "firewall_ids" {
  description = "IDs of the firewall VMs"
  value       = azurerm_linux_virtual_machine.firewall[*].id
}

output "firewall_names" {
  description = "Names of the firewall VMs"
  value       = azurerm_linux_virtual_machine.firewall[*].name
}

output "external_public_ips" {
  description = "External public IP addresses (disabled - using ELB only)"
  value       = var.enable_external_public_ips ? azurerm_public_ip.firewall[*].ip_address : []
}

output "management_public_ips" {
  description = "Management public IP addresses for FortiGate instances"
  value = var.enable_management_public_ips ? {
    fortigate_a = azurerm_public_ip.management_a[0].ip_address
    fortigate_b = azurerm_public_ip.management_b[0].ip_address
  } : {}
}

output "external_private_ips" {
  description = "External private IP addresses"
  value       = azurerm_network_interface.external[*].private_ip_address
}

output "internal_private_ips" {
  description = "Internal private IP addresses"
  value       = azurerm_network_interface.internal[*].private_ip_address
}

output "ha_private_ips" {
  description = "HA private IP addresses"
  value       = azurerm_network_interface.ha[*].private_ip_address
}

output "external_nic_ids" {
  description = "External network interface IDs"
  value       = azurerm_network_interface.external[*].id
}

output "internal_nic_ids" {
  description = "Internal network interface IDs"
  value       = azurerm_network_interface.internal[*].id
}

output "ha_nic_ids" {
  description = "HA network interface IDs"
  value       = azurerm_network_interface.ha[*].id
}

output "external_load_balancer_id" {
  description = "External load balancer ID"
  value       = azurerm_lb.external.id
}

output "internal_load_balancer_id" {
  description = "Internal load balancer ID"
  value       = azurerm_lb.internal.id
}

output "external_load_balancer_frontend_ip" {
  description = "External load balancer frontend public IP address"
  value       = azurerm_public_ip.elb_frontend.ip_address
}

output "internal_load_balancer_frontend_ip" {
  description = "Internal load balancer frontend private IP address"
  value       = azurerm_lb.internal.frontend_ip_configuration[0].private_ip_address
}

output "external_load_balancer_name" {
  description = "External load balancer name"
  value       = azurerm_lb.external.name
}

output "internal_load_balancer_name" {
  description = "Internal load balancer name"
  value       = azurerm_lb.internal.name
}

output "marketplace_agreement_accepted" {
  description = "Whether Fortinet Marketplace terms have been accepted"
  value       = azurerm_marketplace_agreement.fortinet.id != null
}

output "firewall_zones" {
  description = "Availability zones where firewalls are deployed"
  value       = azurerm_linux_virtual_machine.firewall[*].zone
}

output "availability_zones_enabled" {
  description = "Whether availability zones are enabled"
  value       = var.enable_availability_zones
}

output "load_balancer_architecture" {
  description = "Load balancer architecture (ELB-ILB with bidirectional flow)"
  value       = "External Load Balancer (ELB) + Internal Load Balancer (ILB) - Bidirectional Traffic Flow"
}

output "accelerated_networking_enabled" {
  description = "Whether accelerated networking is enabled on all network interfaces"
  value       = var.accelerated_networking
}

output "network_interfaces_with_accelerated_networking" {
  description = "List of network interfaces with accelerated networking enabled"
  value = var.accelerated_networking ? [
    for i in range(var.instance_count) : {
      external = "${var.name_prefix}-${var.fortigate_name_prefix}-ext-nic-${i + 1}"
      internal = "${var.name_prefix}-${var.fortigate_name_prefix}-int-nic-${i + 1}"
      ha = "${var.name_prefix}-${var.fortigate_name_prefix}-ha-nic-${i + 1}"
      ha_management = "${var.name_prefix}-${var.fortigate_name_prefix}-ha-mgmt-nic-${i + 1}"
    }
  ] : []
}

output "route_table_ids" {
  description = "IDs of the route tables for traffic steering"
  value = {
    external = azurerm_route_table.external_route_table.id
    internal = azurerm_route_table.internal_route_table.id
  }
}

 