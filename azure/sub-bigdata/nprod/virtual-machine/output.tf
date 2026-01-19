# ------------------------------------------------------------
# Outputs for Windows Virtual Machines
# ------------------------------------------------------------

# ------------------------------------------------------------
# VM IDs
# ------------------------------------------------------------
output "windows_vm_ids" {
  description = "Azure resource IDs of all Windows Virtual Machines created."
  value       = module.windows_vms.vm_ids
}

# ------------------------------------------------------------
# Private IP Addresses
# ------------------------------------------------------------
output "windows_vm_private_ips" {
  description = "Private IP addresses assigned to each Windows VM."
  value       = module.windows_vms.vm_private_ips
}

# ------------------------------------------------------------
# Public IP Addresses (if applicable)
# ------------------------------------------------------------
output "windows_vm_public_ips" {
  description = "Public IP addresses assigned to VMs that have public IPs enabled."
  value       = module.windows_vms.vm_public_ips
}

# ------------------------------------------------------------
# Network Security Group IDs
# ------------------------------------------------------------
output "windows_vm_nsg_ids" {
  description = "Network Security Group IDs applied to each Windows VM."
  value       = module.windows_vms.nsg_ids
}

# ------------------------------------------------------------
# Log Analytics Workspace
# ------------------------------------------------------------
output "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID used for diagnostic settings."
  value       = data.azurerm_log_analytics_workspace.law.id
}

# ------------------------------------------------------------
# Resource Group
# ------------------------------------------------------------
output "resource_group_name" {
  description = "Resource group where the Windows VMs are deployed."
  value       = data.azurerm_resource_group.rg.name
}

# ------------------------------------------------------------
# Location
# ------------------------------------------------------------
output "location" {
  description = "Azure region where the VMs are deployed."
  value       = "uaenorth"
}
