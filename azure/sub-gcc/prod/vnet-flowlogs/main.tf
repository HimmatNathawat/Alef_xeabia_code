
locals {
  tags = {
    Purpose     = "vnet-flowlogs-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes" 
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# Resource Group for GCC
data "azurerm_resource_group" "rg_gcc" {
  name = "rg-gcc"
}

data "azurerm_virtual_network" "vnet_gcc" {
  name                = "vnet-gcc"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

data "azurerm_storage_account" "log_sa" {
  name                = "saloggcc"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

# ----------------------------------------------------------------------
# Reference existing Resource Group (monitoring RG)
# ----------------------------------------------------------------------
data "azurerm_resource_group" "rg_monitoring" {
  provider = azurerm.global_shared
  name     = "rg-monitoring"
}

data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

resource "azurerm_network_watcher" "uaenorth" {
  name                = "NetworkWatcher_uaenorth"
  location            = data.azurerm_resource_group.rg_gcc.location
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# VNet Flow Logs - Separate module
module "vnet_flow_logs" {
  source     = "../../../../module/azure/vnet-flow-logs"
  depends_on = [azurerm_network_watcher.uaenorth]

  regions                        = [data.azurerm_resource_group.rg_gcc.location]
  network_watcher_resource_group = data.azurerm_resource_group.rg_gcc.name
  vnet_ids = {
    "vnet-gcc" = data.azurerm_virtual_network.vnet_gcc.id
  }
  vnet_region_map = {
    "vnet-gcc" = data.azurerm_resource_group.rg_gcc.location
  }
  storage_account_id                 = data.azurerm_storage_account.log_sa.id
  retention_days                     = 30
  traffic_analytics_enabled          = true
  law_workspace_id                   = data.azurerm_log_analytics_workspace.global_workspace.workspace_id
  law_workspace_region               = data.azurerm_log_analytics_workspace.global_workspace.location
  law_workspace_resource_id          = data.azurerm_log_analytics_workspace.global_workspace.id
  traffic_analytics_interval_minutes = 10

  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}