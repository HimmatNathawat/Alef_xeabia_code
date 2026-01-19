# -------------------------------
# Resource Groups
# -------------------------------
output "rg_gcc_name" {
  description = "The name of the GCC resource group"
  value       = data.azurerm_resource_group.rg_gcc.name
}

output "rg_gcc_location" {
  description = "The location of the GCC resource group"
  value       = data.azurerm_resource_group.rg_gcc.location
}

output "rg_monitoring_name" {
  description = "The name of the monitoring resource group"
  value       = data.azurerm_resource_group.rg_monitoring.name
}

output "network_watcher_rg_name" {
  description = "The name of the Network Watcher resource group"
  value       = data.azurerm_resource_group.network_watcher_rg.name
}

# -------------------------------
# Global DDoS Protection Plan
# -------------------------------
output "global_ddos_plan_id" {
  description = "The ID of the global shared DDoS protection plan"
  value       = data.azurerm_network_ddos_protection_plan.global_shared.id
}

# -------------------------------
# Log Analytics Workspace & Storage
# -------------------------------
output "global_workspace_id" {
  description = "The ID of the global Log Analytics workspace"
  value       = data.azurerm_log_analytics_workspace.global_workspace.id
}

output "global_workspace_name" {
  description = "The name of the global Log Analytics workspace"
  value       = data.azurerm_log_analytics_workspace.global_workspace.name
}

# -------------------------------
# VNet Module Outputs
# -------------------------------
output "vnet_gcc_id" {
  description = "The ID of the GCC virtual network"
  value       = module.vnet.vnet_id
}

output "vnet_gcc_name" {
  description = "The name of the GCC virtual network"
  value       = module.vnet.vnet_name
}

output "vnet_gcc_address_space" {
  description = "The address space of the GCC virtual network"
  value       = module.vnet.vnet_address_space
}

output "vnet_ddos_protection_enabled" {
  description = "Whether DDoS protection is enabled on the VNet"
  value       = module.vnet.ddos_protection_enabled
}

output "vnet_ddos_plan_id" {
  description = "The ID of the DDoS protection plan applied to the VNet"
  value       = module.vnet.ddos_protection_plan_id
}

output "vnet_ddos_plan_name" {
  description = "The name of the DDoS protection plan applied to the VNet"
  value       = module.vnet.ddos_protection_plan_name
}