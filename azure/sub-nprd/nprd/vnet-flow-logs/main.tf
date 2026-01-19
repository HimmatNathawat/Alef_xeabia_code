locals {
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "alef"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

resource "azurerm_network_watcher" "uaenorth" {
  name                = "NetworkWatcher_uaenorth"
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  tags     = merge(local.tags, {
      Created = formatdate("YYYY-MM-DD", timestamp())
    })
     lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# VNet Flow Logs - Separate module
module "vnet_flow_logs" {
  source = "../../../../module/azure/vnet-flow-logs"
  depends_on = [ azurerm_network_watcher.uaenorth ]
  
  regions = [data.azurerm_resource_group.rg_nprd.location]
  network_watcher_resource_group = data.azurerm_resource_group.rg_nprd.name
  vnet_ids = {
    "vnet-nprd" = data.azurerm_virtual_network.vnet_nprd.id
  }
  vnet_region_map = {
    "vnet-nprd" = data.azurerm_resource_group.rg_nprd.location
  }
  storage_account_id = data.azurerm_storage_account.log_sa.id
  retention_days = 30
  traffic_analytics_enabled = true
  law_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.workspace_id
  law_workspace_region = data.azurerm_log_analytics_workspace.global_workspace.location
  law_workspace_resource_id = data.azurerm_log_analytics_workspace.global_workspace.id
  traffic_analytics_interval_minutes = 10
  tags     = merge(local.tags, {
      Created = formatdate("YYYY-MM-DD", timestamp())
    })
}
