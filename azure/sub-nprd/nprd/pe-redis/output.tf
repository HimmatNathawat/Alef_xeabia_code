##########################
# Resource Group Outputs #
##########################
output "rg_nprd_name" {
  description = "Name of the resource group"
  value       = data.azurerm_resource_group.rg_nprd.name
}

output "rg_nprd_location" {
  description = "Location of the resource group"
  value       = data.azurerm_resource_group.rg_nprd.location
}

##############################
# Virtual Network & Subnet   #
##############################
output "vnet_nprd_name" {
  description = "Name of the virtual network"
  value       = data.azurerm_virtual_network.vnet_nprd.name
}

output "subnet_iaas_id" {
  description = "ID of the subnet used for the private endpoint"
  value       = data.azurerm_subnet.subnet_iaas.id
}

##############################
# Redis Cache Outputs        #
##############################
output "redis_cache_id" {
  description = "ID of the Redis Cache"
  value       = data.azurerm_redis_cache.redis_cache.id
}

output "redis_cache_name" {
  description = "Name of the Redis Cache"
  value       = data.azurerm_redis_cache.redis_cache.name
}

##############################
# Private DNS Zone           #
##############################
output "redis_private_dns_zone_id" {
  description = "ID of the Private DNS Zone for Redis"
  value       = data.azurerm_private_dns_zone.redis_dns.id
}

output "redis_private_dns_zone_name" {
  description = "Name of the Private DNS Zone for Redis"
  value       = data.azurerm_private_dns_zone.redis_dns.name
}