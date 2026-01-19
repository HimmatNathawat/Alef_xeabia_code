locals {
  tags = {
    Purpose     = "vnet-bigdata-nonprod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# Resource Group for Non-Prod
data "azurerm_resource_group" "rg_nprd" {
  name = "rg-bg-nprod"
}

# Global Shared DDoS Protection Plan
data "azurerm_network_ddos_protection_plan" "global_shared" {
  provider            = azurerm.global_shared
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}

# ----------------------------------------------------------------------
# Reference existing Resource Group (monitoring RG)
# ----------------------------------------------------------------------
data "azurerm_resource_group" "rg_monitoring" {
  provider = azurerm.global_shared
  name     = "rg-monitoring"
}

data "azurerm_resource_group" "network_watcher_rg" {
  name = "rg-bg-nprod"
}

# ----------------------------------------------------------------------
# Reference existing Log Analytics Workspace
# ----------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

data "azurerm_storage_account" "log_sa" {
  name                = "salogbgnprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

# VNet Module
module "vnet" {
  source              = "../../../../module/azure/vnet"
  name                = "vnet-bg-nprod"
  address_space       = ["10.210.0.0/21"]
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name

  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id

  # pass LAW id for diagnostics
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id

  tags = local.tags
}

resource "azurerm_network_watcher" "uaenorth" {
  name                = "NetworkWatcher_uaenorth"
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

module "vnet_flow_logs_nprd" {
  source = "../../../../module/azure/vnet-flow-logs"
  depends_on = [ azurerm_network_watcher.uaenorth ]

  regions                            = [data.azurerm_resource_group.rg_nprd.location]
  network_watcher_resource_group     = data.azurerm_resource_group.rg_nprd.name
  vnet_ids                           = { "vnet-bg-nprod" = module.vnet.vnet_id }
  vnet_region_map                    = { "vnet-bg-nprod" = "uaenorth" }
  storage_account_id                 = data.azurerm_storage_account.log_sa.id
  retention_days                     = 30
  traffic_analytics_enabled          = true
  law_workspace_id                   = data.azurerm_log_analytics_workspace.global_workspace.workspace_id
  law_workspace_region               = data.azurerm_log_analytics_workspace.global_workspace.location
  law_workspace_resource_id          = data.azurerm_log_analytics_workspace.global_workspace.id
  traffic_analytics_interval_minutes = 10
}
