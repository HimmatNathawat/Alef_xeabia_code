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
 
# Data Blocks
# Resource Group for Redis
data "azurerm_resource_group" "rg_qa" {
  name = "rg-qa"
}
 
data "azurerm_storage_account" "saqalogs" {
  name                = "saqalogs"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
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
  name                = "redis-cache-alef-qa"
  location            = data.azurerm_resource_group.rg_qa.location
  resource_group_name = data.azurerm_resource_group.rg_qa.name
 
  sku_name             = "Premium"
  capacity             = 1
  family               = "P"
  non_ssl_port_enabled = true
  minimum_tls_version  = "1.2"
  shard_count          = 3
  replicas_per_master  = 1
 
  public_network_access_enabled = false
 
  identity_type      = "SystemAssigned"
  storage_account_id = data.azurerm_storage_account.saqalogs.id
 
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
 
# Redis Cache Module
module "qa-uae-redis" {
  source              = "../../../../module/azure/redis-cache"
  name                = "redis-cache-qa-uae"
  location            = data.azurerm_resource_group.rg_qa.location
  resource_group_name = data.azurerm_resource_group.rg_qa.name
 
  sku_name             = "Standard"
  capacity             = 1
  family               = "C"
  non_ssl_port_enabled = false
  minimum_tls_version  = "1.2"
  replicas_per_master  = null
 
  public_network_access_enabled = false
 
  identity_type              = "SystemAssigned"
  storage_account_id         = data.azurerm_storage_account.saqalogs.id
 
 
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
 
# Redis Cache Module
module "redis_cache_alef_qa" {
  source              = "../../../../module/azure/redis-cache"
  name                = "redis-cache-qa-session-store"
  location            = data.azurerm_resource_group.rg_qa.location
  resource_group_name = data.azurerm_resource_group.rg_qa.name
 
  sku_name             = "Standard"
  capacity             = 1
  family               = "C"
  non_ssl_port_enabled = true
  minimum_tls_version  = "1.2"
  replicas_per_master  = null
 
  public_network_access_enabled = false
 
  identity_type              = "SystemAssigned"
  storage_account_id         = data.azurerm_storage_account.saqalogs.id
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
 