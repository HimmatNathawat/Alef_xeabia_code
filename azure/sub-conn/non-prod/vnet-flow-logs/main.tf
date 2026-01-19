locals {
  tags = {
    Purpose     = "connectivity-flow-logs"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}

# Network Watcher - Create if doesn't exist
resource "azurerm_network_watcher" "uaenorth" {
  name                = "NetworkWatcher_uaenorth"
  location            = data.azurerm_resource_group.rg_nprod.location
  resource_group_name = "NetworkWatcherRG"  # Azure's default RG for Network Watchers
  
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
  
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"], resource_group_name]
  }
}

# VNet Flow Logs
module "vnet_flow_logs" {
  source     = "../../../../module/azure/vnet-flow-logs"
  depends_on = [azurerm_network_watcher.uaenorth]
  
  regions                        = [data.azurerm_resource_group.rg_nprod.location]
  network_watcher_resource_group = "NetworkWatcherRG"
  
  vnet_ids = {
    "vnet-nprod" = data.azurerm_virtual_network.vnet_nprod.id
  }
  
  vnet_region_map = {
    "vnet-nprod" = data.azurerm_resource_group.rg_nprod.location
  }
  
  # Storage account in sub-devops
  storage_account_id = data.azurerm_storage_account.log_sa_devops.id
  retention_days     = 30
  
  # Traffic Analytics
  traffic_analytics_enabled          = true
  law_workspace_id                   = data.azurerm_log_analytics_workspace.global_workspace.workspace_id
  law_workspace_region               = data.azurerm_log_analytics_workspace.global_workspace.location
  law_workspace_resource_id          = data.azurerm_log_analytics_workspace.global_workspace.id
  traffic_analytics_interval_minutes = 10
  
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}

