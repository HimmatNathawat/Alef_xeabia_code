locals {
  tags = {
    Purpose     = "moe-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# Resource Group for Non-Prod
data "azurerm_resource_group" "rg_moe" {
  name = "rg-moe"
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

# ----------------------------------------------------------------------
# Reference existing Log Analytics Workspace
# ----------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

# VNet Module
module "vnet" {
  source              = "../../../../module/azure/vnet"
  name                = "vnet-moe"
  address_space       = ["10.201.0.0/21"]
  location            = data.azurerm_resource_group.rg_moe.location
  resource_group_name = data.azurerm_resource_group.rg_moe.name

  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id

  # pass LAW id for diagnostics
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id

  tags = local.tags
}