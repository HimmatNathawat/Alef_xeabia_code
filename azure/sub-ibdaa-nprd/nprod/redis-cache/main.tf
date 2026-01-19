#drift check
locals {
  tags = {
    Purpose     = "ibdaa-nprod-redis-cache"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

# Data Blocks
# Resource Group for Redis
data "azurerm_resource_group" "rg_ibdaa_nprod" {
  name = "rg-ibdaa-nprod"
}

# Virtual Network & Subnet for Private Endpoint
data "azurerm_virtual_network" "vnet_ibdaa_nprod" {
  name                = "vnet-ibdaa-nprod"
  resource_group_name = "rg-ibdaa-nprod"
}

data "azurerm_subnet" "subnet_iaas" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  resource_group_name  = data.azurerm_virtual_network.vnet_ibdaa_nprod.resource_group_name
}

# Private DNS Zone (already provisioned in another subscription & RG)
data "azurerm_private_dns_zone" "redis_dns" {
  provider            = azurerm.dns_nprod
  name                = "privatelink.redis.cache.windows.net"
  resource_group_name = "rg-nprod"
}

data "azurerm_storage_account" "sa" {
  name                = "salogibdaanprod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_nprod.name
}

# Redis Cache Module
module "redis_cache" {
  source              = "../../../../module/azure/redis-cache"
  name                = "redis-cache-ibdaa-nprod"
  location            = data.azurerm_resource_group.rg_ibdaa_nprod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_nprod.name

  sku_name             = "Standard" # Redis version 6.x (Azure-managed)
  capacity             = 2
  family               = "C"
  non_ssl_port_enabled = true
  minimum_tls_version  = "1.2"
  replicas_per_master  = null

  public_network_access_enabled = false

  identity_type      = "SystemAssigned"
  storage_account_id = data.azurerm_storage_account.sa.id

  tags = local.tags
}

# Redis Private Endpoint Module
module "redis_private_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_ibdaa_nprod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_nprod.name
  subnet_id           = data.azurerm_subnet.subnet_iaas.id

  # Private Endpoint target
  target_resource_id = module.redis_cache.redis_cache_id

  # Endpoints config
  endpoints = {
    redis = {
      endpoint_name    = "pe-redis-ibdaa-nprod"
      connection_name  = "pe-conn-alef-redis-ibdaa-nprod"
      subresource_name = "redisCache"
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.redis_dns.id
      }
    }
  }

  tags = local.tags
}