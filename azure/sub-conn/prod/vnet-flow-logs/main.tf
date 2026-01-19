locals {
  tags = {
    Purpose     = "connectivity-flow-logs"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# VNet Flow Logs (Network Watcher already created by non-prod deployment)
module "vnet_flow_logs" {
  source = "../../../../module/azure/vnet-flow-logs"
  
  regions                        = [data.azurerm_resource_group.rg_prod.location]
  network_watcher_resource_group = "NetworkWatcherRG"
  
  vnet_ids = {
    "vnet-prod" = data.azurerm_virtual_network.vnet_prod.id
  }
  
  vnet_region_map = {
    "vnet-prod" = data.azurerm_resource_group.rg_prod.location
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

