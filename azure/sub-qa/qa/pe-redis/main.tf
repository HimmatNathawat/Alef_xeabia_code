locals {
  tags = {
    Purpose     = "qa-redis-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "qa"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

data "azurerm_resource_group" "rg_qa" {
  name = "rg-qa"
}

# Virtual Network & Subnet for Private Endpoint
data "azurerm_virtual_network" "vnet_qa" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}

data "azurerm_subnet" "subnet_iaas" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_qa.name
  resource_group_name  = data.azurerm_virtual_network.vnet_qa.resource_group_name
}

# Private DNS Zone (already provisioned in another subscription & RG)
data "azurerm_private_dns_zone" "redis_dns" {
  provider            = azurerm.dns_nprod
  name                = "privatelink.redis.cache.windows.net"
  resource_group_name = "rg-nprod"
}

data "azurerm_redis_cache" "redis_cache" {
  name                = "redis-cache-alef-qa"
  resource_group_name = data.azurerm_virtual_network.vnet_qa.resource_group_name
}

# Redis Private Endpoint Module
module "redis_private_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_qa.location
  resource_group_name = data.azurerm_resource_group.rg_qa.name
  subnet_id           = data.azurerm_subnet.subnet_iaas.id

  # Private Endpoint target
  target_resource_id = data.azurerm_redis_cache.redis_cache.id

  # Endpoints config
  endpoints = {
    redis = {
      endpoint_name    = "pe-redis-qa"
      connection_name  = "pe-conn-alef-redis-qa"
      subresource_name = "redisCache"
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.redis_dns.id
      }
    }
  }

  tags = local.tags
}