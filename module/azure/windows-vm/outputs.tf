# ------------------------------------------------------------
# Outputs for Windows VM Module
# ------------------------------------------------------------

# Output: VM IDs
output "vm_ids" {
  description = "IDs of all Windows VMs created."
  value       = { for k, v in azurerm_windows_virtual_machine.vm : k => v.id }
}

# Output: VM Private IPs
output "vm_private_ips" {
  description = "Private IP addresses of all Windows VMs."
  value       = { for k, v in azurerm_network_interface.nic : k => v.private_ip_address }
}

# Output: VM Public IPs (if any)
output "vm_public_ips" {
  description = "Public IP addresses for VMs with public IPs enabled."
  value       = { for k, v in azurerm_public_ip.pip : k => v.ip_address }
}

# Output: NSG IDs
output "nsg_ids" {
  description = "IDs of all Network Security Groups created per VM."
  value       = var.enable_nsg ? { for k, v in azurerm_network_security_group.nsg : k => v.id } : {}
}

# Output: Backup-protected VM IDs
output "backup_vm_ids" {
  description = "List of VM IDs protected by Azure Backup."
  value       = var.enable_backup ? { for k, v in azurerm_backup_protected_vm.vm_backup : k => v.source_vm_id } : {}
}

# Output: Diagnostics setting names
output "diagnostic_settings" {
  description = "Diagnostic setting names for VMs with monitoring enabled."
  value       = var.enable_diagnostics ? { for k, v in azurerm_monitor_diagnostic_setting.vm_diagnostics : k => v.name } : {}
}
