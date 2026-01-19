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

# Data Blocks
# Resource Group for Redis
data "azurerm_resource_group" "rg_nprd" {
  name = "rg-nprd"
}

data "azurerm_storage_account" "sa" {
  name                = "nprdsalog"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

# Redis Cache Module
module "redis_cache" {
  source              = "../../../../module/azure/redis-cache"
  name                = "redis-cache-nprd"
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name

  sku_name             = "Premium"
  capacity             = 1
  family               = "P"
  non_ssl_port_enabled = false
  minimum_tls_version  = "1.2"
  shard_count          = 1
  replicas_per_master  = 1

  public_network_access_enabled = false

  identity_type              = "SystemAssigned"
  storage_account_id = data.azurerm_storage_account.sa.id

  tags = local.tags
}