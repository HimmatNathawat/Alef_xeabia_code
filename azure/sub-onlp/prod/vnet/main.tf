locals {
  tags = {
    Purpose     = "onlp-infrastructure"
    Owner       = "alef"
    Build       = "IAC"
    Environment = "onlp"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
    costcentre  = "onlp001"
  }
}

# Resource Group for onlp
data "azurerm_resource_group" "rg_onlp" {
  name = "rg-onlp"
}

# Resource Group for monitoring (global shared)
data "azurerm_resource_group" "rg_monitoring" {
  name = "rg-monitoring"
  provider = azurerm.global_shared
}

# Global DDOS Protection Plan
data "azurerm_network_ddos_protection_plan" "global_shared" {
  provider            = azurerm.global_shared
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}

# ----------------------------------------------------------------------
# Reference existing Log Analytics Workspace
# ----------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

# ----------------------------------------------------------------------
# VNet Module
# ----------------------------------------------------------------------

module "vnet" {
  source                     = "../../../../module/azure/vnet"
  name                       = "vnet-onlp"
  address_space              = ["10.212.0.0/21"]
  location                   = "UAE North"

  resource_group_name        = data.azurerm_resource_group.rg_onlp.name
  enable_ddos_protection     = true
  use_global_ddos_plan       = true
  global_ddos_plan_id        = data.azurerm_network_ddos_protection_plan.global_shared.id
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}
