locals {
  tags = {
    Purpose     = "gcc-prod-redis-cache"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

# Data Blocks
# Resource Group for Redis
data "azurerm_resource_group" "gcc_rg" {
  name = "rg-gcc"
}

# Virtual Network & Subnet for Private Endpoint
data "azurerm_virtual_network" "vnet_gcc" {
  name                = "vnet-gcc"
  resource_group_name = "rg-gcc"
}

data "azurerm_subnet" "subnet_iaas" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  resource_group_name  = data.azurerm_virtual_network.vnet_gcc.resource_group_name
}

# Private DNS Zone (already provisioned in another subscription & RG)
data "azurerm_private_dns_zone" "redis_dns" {
  provider            = azurerm.dns_prod
  name                = "privatelink.redis.cache.windows.net"
  resource_group_name = "rg-prod"
}

data "azurerm_storage_account" "sa" {
  name                = "saloggcc"
  resource_group_name = data.azurerm_resource_group.gcc_rg.name
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.connectivity
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Redis Cache Module
module "redis_cache_gcc" {
  source              = "../../../../module/azure/redis-cache" 
  name                = "redis-cache-gcc"
  location            = data.azurerm_resource_group.gcc_rg.location
  resource_group_name = data.azurerm_resource_group.gcc_rg.name

  sku_name             = "Premium"
  capacity             = 1
  family               = "P"
  non_ssl_port_enabled = false
  minimum_tls_version  = "1.2"
  replicas_per_master  = null
  shard_count          = 1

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

# Redis Private Endpoint Module
module "redis_private_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.gcc_rg.location
  resource_group_name = data.azurerm_resource_group.gcc_rg.name
  subnet_id           = data.azurerm_subnet.subnet_iaas.id

  # Private Endpoint target
  target_resource_id = module.redis_cache_gcc.redis_cache_id

  # Endpoints config
  endpoints = {
    redis = {
      endpoint_name    = "pe-redis-cache-gcc"
      connection_name  = "pe-conn-redis-cache-gcc"
      subresource_name = "redisCache"
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.redis_dns.id
      }
    }
  }

  tags = local.tags
}



# 2.............redis-cluster ...............................
module "redis_cluster" {
  source              = "../../../../module/azure/redis-cache"
  name                = "redis-cluster"
  location            = data.azurerm_resource_group.gcc_rg.location
  resource_group_name = data.azurerm_resource_group.gcc_rg.name

  sku_name             = "Standard"
  capacity             = 1
  family               = "C"
  non_ssl_port_enabled = false
  minimum_tls_version  = "1.2"
  replicas_per_master  = null
  shard_count          = null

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

# Redis Private Endpoint Module
module "redis-cluster_private_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.gcc_rg.location
  resource_group_name = data.azurerm_resource_group.gcc_rg.name
  subnet_id           = data.azurerm_subnet.subnet_iaas.id

  # Private Endpoint target
  target_resource_id = module.redis_cluster.redis_cache_id

  # Endpoints config
  endpoints = {
    redis = {
      endpoint_name    = "pe-redis-cluster"
      connection_name  = "pe-conn-redis-cluster-gcc"
      subresource_name = "redisCache"
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.redis_dns.id
      }
    }
  }

  tags = local.tags
}



# 3.............session_store ...............................
module "session_store" {
  source              = "../../../../module/azure/redis-cache"
  name                = "session-store"
  location            = data.azurerm_resource_group.gcc_rg.location
  resource_group_name = data.azurerm_resource_group.gcc_rg.name

  sku_name             = "Standard"
  capacity             = 1
  family               = "C"
  non_ssl_port_enabled = false
  minimum_tls_version  = "1.2"
  replicas_per_master  = null
  shard_count          = null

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

# Redis Private Endpoint Module
module "session_store_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.gcc_rg.location
  resource_group_name = data.azurerm_resource_group.gcc_rg.name
  subnet_id           = data.azurerm_subnet.subnet_iaas.id

  # Private Endpoint target
  target_resource_id = module.session_store.redis_cache_id

  # Endpoints config
  endpoints = {
    redis = {
      endpoint_name    = "pe-session-store"
      connection_name  = "pe-conn-session-store-gcc"
      subresource_name = "redisCache"
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.redis_dns.id
      }
    }
  }

  tags = local.tags
}
