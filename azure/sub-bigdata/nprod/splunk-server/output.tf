# Virtual Machines Outputs

# VM Information
output "vm_ids" {
  description = "Map of VM names to their IDs"
  value       = module.linux_vms.vm_ids
}

output "vm_names" {
  description = "List of VM names"
  value       = module.linux_vms.vm_names
}

output "vm_private_ips" {
  description = "Map of VM names to their private IP addresses"
  value       = module.linux_vms.vm_private_ips
}

output "vm_public_ips" {
  description = "Map of VM names to their public IP addresses (only for VMs with public IP enabled)"
  value       = module.linux_vms.vm_public_ips
}

output "vm_nic_ids" {
  description = "Map of VM names to their NIC IDs"
  value       = module.linux_vms.nic_ids
}

output "vm_public_ip_ids" {
  description = "Map of VM names to their public IP IDs"
  value       = module.linux_vms.public_ip_ids
}

# Backup Information - Removed as requested

# Log Analytics Information
output "log_analytics_workspace_id" {
  description = "ID of the existing Log Analytics workspace"
  value       = data.azurerm_log_analytics_workspace.existing.id
}

output "log_analytics_workspace_name" {
  description = "Name of the existing Log Analytics workspace"
  value       = data.azurerm_log_analytics_workspace.existing.name
}

# VM Diagnostic Settings Information
output "vm_diagnostic_settings" {
  description = "Map of VM names to their diagnostic setting IDs"
  value       = module.linux_vms.vm_diagnostic_settings
}

# Key Vault Information
output "key_vault_id" {
  description = "ID of the Key Vault used for VM credentials"
  value       = data.azurerm_key_vault.vm_credentials.id
}

output "key_vault_name" {
  description = "Name of the Key Vault used for VM credentials"
  value       = data.azurerm_key_vault.vm_credentials.name
}

output "key_vault_uri" {
  description = "URI of the Key Vault used for VM credentials"
  value       = data.azurerm_key_vault.vm_credentials.vault_uri
}

# Network Information
output "subnet_id" {
  description = "ID of the subnet where VMs are deployed"
  value       = data.azurerm_subnet.subnet.id
}

output "vnet_id" {
  description = "ID of the virtual network where VMs are deployed"
  value       = data.azurerm_virtual_network.vnet_bg_nprod.id
}

output "resource_group_name" {
  description = "Name of the resource group"
  value       = data.azurerm_resource_group.rg_bg_nprod.name
}

output "location" {
  description = "Azure region where resources are deployed"
  value       = data.azurerm_resource_group.rg_bg_nprod.location
}

# SentinelOne Information
output "sentinelone_extension_ids" {
  description = "Map of VM names to their SentinelOne extension IDs"
  value       = module.linux_vms.sentinelone_extension_ids
}

output "sentinelone_extension_names" {
  description = "Map of VM names to their SentinelOne extension names"
  value       = module.linux_vms.sentinelone_extension_names
}

# Summary Information
output "vm_count" {
  description = "Total number of VMs created"
  value       = length(module.linux_vms.vm_names)
}

output "vms_with_public_ip" {
  description = "List of VMs that have public IP addresses"
  value       = keys(module.linux_vms.vm_public_ips)
}



output "vms_with_sentinelone" {
  description = "List of VMs that have SentinelOne extension installed"
  value       = keys(module.linux_vms.sentinelone_extension_ids)
}

# NSG Information
output "nsg_ids" {
  description = "Map of VM names to their NSG IDs"
  value       = module.linux_vms.nsg_ids
}

output "nsg_names" {
  description = "Map of VM names to their NSG names"
  value       = module.linux_vms.nsg_names
}

output "nsg_rules" {
  description = "Map of NSG rule names to their details"
  value       = module.linux_vms.nsg_rules
}

output "vms_with_nsg" {
  description = "List of VMs that have NSG associated"
  value       = keys(module.linux_vms.nsg_ids)
}