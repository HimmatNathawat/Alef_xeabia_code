#######################################
# Outputs for DNS Configuration
#######################################

# Resource Group
output "dns_resource_group_name" {
  value       = "rg-prod"
  description = "Resource group for all DNS zones"
}

# -------------------------------
# VNet Outputs
# -------------------------------
output "prod_vnet_id" {
  value       = data.azurerm_virtual_network.prod_vnet.id
  description = "Production VNet ID"
}

output "gcc_vnet_id" {
  value       = data.azurerm_virtual_network.vnet_gcc_prod.id
  description = "GCC VNet ID"
}

output "ibdaa_vnet_id" {
  value       = data.azurerm_virtual_network.vnet_ibdaa_prod.id
  description = "IBDAA VNet ID"
}

# -------------------------------
# GCC DNS Module Outputs
# -------------------------------
output "gcc_dns_zone_output" {
  value       = module.dns_gcc
  description = "Outputs from GCC DNS module"
}

# -------------------------------
# IBDAA DNS Module Outputs
# -------------------------------
output "ibdaa_dns_zone_output" {
  value       = module.dns_ibdaa
  description = "Outputs from IBDAA DNS module"
}

# -------------------------------
# Manual DNS Links Outputs
# -------------------------------



output "eventhub_link_name" {
  value       = azurerm_private_dns_zone_virtual_network_link.eventhub_link.name
  description = "Event Hub DNS link name for IBDAA"
}
output "kv_ibdaa_prod_link" {
  value       = azurerm_private_dns_zone_virtual_network_link.kv_ibdaa_prod_link.id
  description = "Key Vault DNS link ID for IBDAA"

}
output "acr_ibdaa_prod_link" {
  value       = azurerm_private_dns_zone_virtual_network_link.acr_ibdaa_prod_link.id
  description = "ACR DNS link ID for IBDAA"

}
output "redis_ibdaa_prod_link" {
  value       = azurerm_private_dns_zone_virtual_network_link.redis_ibdaa_prod_link.id
  description = "Redis Cache DNS link ID for IBDAA"
}
output "mysql_ibdaa_prod_link" {
  value       = azurerm_private_dns_zone_virtual_network_link.mysql_ibdaa_prod_link.id
  description = "MySQL DNS link ID for IBDAA"

}
#  >>>>>>>>>>>>>>>>>>>>output for QA VNet links <<<<<<<<<<<<<<<<<<<<#

output "acr_qa_prod_link" {
  value       = azurerm_private_dns_zone_virtual_network_link.acr_qa_prod_link.id
  description = "ACR DNS link ID for qa"

}
