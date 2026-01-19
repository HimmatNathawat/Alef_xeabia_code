locals {
  tags = {
    Purpose     = "nonprod-redis-cache"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "rg_nprd" {
  name = "rg-nprd"
}

# Virtual Network & Subnet for Private Endpoint
data "azurerm_virtual_network" "vnet_nprd" {
  name                = "vnet-nprd"
  resource_group_name = "rg-nprd"
}

data "azurerm_subnet" "subnet_iaas" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_nprd.name
  resource_group_name  = data.azurerm_virtual_network.vnet_nprd.resource_group_name
}

# Private DNS Zone (already provisioned in another subscription & RG)
data "azurerm_private_dns_zone" "redis_dns" {
  provider            = azurerm.dns_nprod
  name                = "privatelink.redis.cache.windows.net"
  resource_group_name = "rg-nprod"
}

data "azurerm_redis_cache" "redis_cache" {
  name                = "redis-cache-nprd"
  resource_group_name = data.azurerm_virtual_network.vnet_nprd.resource_group_name
}

# Redis Private Endpoint Module
module "redis_private_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  subnet_id           = data.azurerm_subnet.subnet_iaas.id

  # Private Endpoint target
  target_resource_id = data.azurerm_redis_cache.redis_cache.id

  # Endpoints config
  endpoints = {
    redis = {
      endpoint_name    = "pe-redis-nprd"
      connection_name  = "pe-conn-alef-redis-nprd"
      subresource_name = "redisCache"
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.redis_dns.id
      }
    }
  }

  tags = local.tags
}