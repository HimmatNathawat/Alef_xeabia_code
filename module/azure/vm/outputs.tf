# VM IDs for extensions
output "vm_ids" {
  description = "Map of VM names to their IDs"
  value       = { for k, vm in azurerm_linux_virtual_machine.vm : k => vm.id }
}

# VM private IPs
output "vm_private_ips" {
  description = "Map of VM names to their private IP addresses"
  value       = { for k, nic in azurerm_network_interface.nic : k => nic.ip_configuration[0].private_ip_address }
}

# VM public IPs (only for VMs with public IP enabled)
output "vm_public_ips" {
  description = "Map of VM names to their public IP addresses"
  value       = { for k, pip in azurerm_public_ip.pip : k => pip.ip_address }
}

# NIC IDs
output "nic_ids" {
  description = "Map of VM names to their NIC IDs"
  value       = { for k, nic in azurerm_network_interface.nic : k => nic.id }
}

# VM Names
output "vm_names" {
  description = "List of VM names"
  value       = keys(azurerm_linux_virtual_machine.vm)
}

# Public IP IDs
output "public_ip_ids" {
  description = "Map of VM names to their public IP IDs"
  value       = { for k, pip in azurerm_public_ip.pip : k => pip.id }
}

# Backup Instance IDs
output "backup_instance_ids" {
  description = "Map of VM names to their backup instance IDs"
  value       = { for k, backup in azurerm_backup_protected_vm.vm_backup : k => backup.id }
}

# Backup Instance Names (using VM names since backup protected VM doesn't have name attribute)
output "backup_instance_names" {
  description = "Map of VM names to their backup instance names"
  value       = { for k, backup in azurerm_backup_protected_vm.vm_backup : k => k }
}

# VM Diagnostic Settings
output "vm_diagnostic_settings" {
  description = "Map of VM names to their diagnostic setting IDs"
  value       = var.enable_diagnostics && var.log_analytics_workspace_id != null ? { for k, diag in azurerm_monitor_diagnostic_setting.vm_diagnostics : k => diag.id } : {}
}

# SentinelOne Extension
output "sentinelone_extension_ids" {
  description = "Map of VM names to their SentinelOne extension IDs"
  value       = var.enable_sentinelone ? { for k, ext in azurerm_virtual_machine_extension.sentinelone : k => ext.id } : {}
}

output "sentinelone_extension_names" {
  description = "Map of VM names to their SentinelOne extension names"
  value       = var.enable_sentinelone ? { for k, ext in azurerm_virtual_machine_extension.sentinelone : k => ext.name } : {}
}

# Note: provisioning_state attribute is not available for azurerm_virtual_machine_extension

# NSG Outputs
output "nsg_ids" {
  description = "Map of VM names to their NSG IDs"
  value       = var.enable_nsg ? { for k, nsg in azurerm_network_security_group.nsg : k => nsg.id } : {}
}

output "nsg_names" {
  description = "Map of VM names to their NSG names"
  value       = var.enable_nsg ? { for k, nsg in azurerm_network_security_group.nsg : k => nsg.name } : {}
}

output "nsg_rules" {
  description = "Map of NSG rule names to their details"
  value       = var.enable_nsg ? { for k, rule in azurerm_network_security_rule.nsg_rules : k => rule } : {}
}

# VM Principal IDs (for system-assigned managed identities)
output "vm_principal_ids" {
  description = "Map of VM names to their system-assigned managed identity principal IDs"
  value = {
    for k, vm in azurerm_linux_virtual_machine.vm : k => try(vm.identity[0].principal_id, null)
  }
}