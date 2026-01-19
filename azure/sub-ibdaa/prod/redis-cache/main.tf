locals {
  tags = {
    Purpose     = "ibdaa-prod-redis-cache"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
  perf_tags = {
    Purpose     = "ibdaa-perf-redis-cache"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "perf"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

# Data Blocks
# Resource Group for Redis
data "azurerm_resource_group" "rg_ibdaa_prod" {
  name = "rg-ibdaa-prod"
}

# Virtual Network & Subnet for Private Endpoint
data "azurerm_virtual_network" "vnet_ibdaa_prod" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = "rg-ibdaa-prod"
}

data "azurerm_subnet" "subnet_iaas" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_prod.name
  resource_group_name  = data.azurerm_virtual_network.vnet_ibdaa_prod.resource_group_name
}

# Private DNS Zone (already provisioned in another subscription & RG)
data "azurerm_private_dns_zone" "redis_dns" {
  provider            = azurerm.dns_prod
  name                = "privatelink.redis.cache.windows.net"
  resource_group_name = "rg-prod"
}

data "azurerm_storage_account" "sa" {
  name                = "salogibdaaprod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.sub_conn
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Redis Cache Module
module "redis_cache" {
  source              = "../../../../module/azure/redis-cache"
  name                = "redis-cache-ibdaa-prod"
  location            = data.azurerm_resource_group.rg_ibdaa_prod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name

  sku_name             = "Standard"
  capacity             = 3
  family               = "C"
  non_ssl_port_enabled = false
  minimum_tls_version  = "1.2"
  replicas_per_master  = null

  public_network_access_enabled = false

  identity_type      = "SystemAssigned"
  storage_account_id = data.azurerm_storage_account.sa.id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    cpu_critical           = { enabled = true, threshold = 90, severity = 1 }
    cpu_high               = { enabled = true, threshold = 80, severity = 2 }
    memory_critical        = { enabled = true, threshold = 95, severity = 2 }
    memory_high            = { enabled = true, threshold = 85, severity = 3 }
    connected_clients_high = { enabled = true, threshold = 80, severity = 3 }
    evicted_keys           = { enabled = true, threshold = 100, severity = 4 }
    cache_latency          = { enabled = true, threshold = 100, severity = 2 }
    cache_miss_high        = { enabled = true, threshold = 50, severity = 1 }
    server_load_high       = { enabled = true, threshold = 80, severity = 3 }
  }

  tags = local.tags
}

module "redis_cache_perf" {
  source              = "../../../../module/azure/redis-cache"
  name                = "redis-cache-ibdaa-perf"
  location            = data.azurerm_resource_group.rg_ibdaa_prod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name

  sku_name             = "Standard"
  capacity             = 3
  family               = "C"
  non_ssl_port_enabled = true
  minimum_tls_version  = "1.2"
  replicas_per_master  = null

  public_network_access_enabled = false

  identity_type      = "SystemAssigned"
  storage_account_id = data.azurerm_storage_account.sa.id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    cpu_critical           = { enabled = true, threshold = 90, severity = 1 }
    cpu_high               = { enabled = true, threshold = 80, severity = 2 }
    memory_critical        = { enabled = true, threshold = 95, severity = 2 }
    memory_high            = { enabled = true, threshold = 85, severity = 3 }
    connected_clients_high = { enabled = true, threshold = 80, severity = 3 }
    evicted_keys           = { enabled = true, threshold = 100, severity = 4 }
    cache_latency          = { enabled = true, threshold = 100, severity = 2 }
    cache_miss_high        = { enabled = true, threshold = 50, severity = 1 }
    server_load_high       = { enabled = true, threshold = 80, severity = 3 }
  }

  tags = local.tags
}

# Redis Prod Private Endpoint Module
module "redis_private_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_ibdaa_prod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name
  subnet_id           = data.azurerm_subnet.subnet_iaas.id

  # Private Endpoint target
  target_resource_id = module.redis_cache.redis_cache_id

  # Endpoints config
  endpoints = {
    redis = {
      endpoint_name    = "pe-redis-ibdaa-prod"
      connection_name  = "pe-conn-alef-redis-ibdaa-prod"
      subresource_name = "redisCache"
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.redis_dns.id
      }
    }
  }

  tags = local.tags
}

# Redis Perf Private Endpoint Module
module "redis_private_endpoint_perf" {
  source = "../../../../module/azure/private-endpoint"
  # Required by module
  location            = data.azurerm_resource_group.rg_ibdaa_prod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name
  subnet_id           = data.azurerm_subnet.subnet_iaas.id

  # Private Endpoint target
  target_resource_id = module.redis_cache_perf.redis_cache_id

  # Endpoints config
  endpoints = {
    redis = {
      endpoint_name    = "pe-redis-ibdaa-perf"
      connection_name  = "pe-conn-alef-redis-ibdaa-perf"
      subresource_name = "redisCache"
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.redis_dns.id
      }
    }
  }

  tags = local.perf_tags
}
