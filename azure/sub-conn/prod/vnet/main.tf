locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# Resource Group for Prod
data "azurerm_resource_group" "rg_prod" {
  name = "rg-prod"
}

# ----------------------------------------------------------------------
# Reference existing Resource Group (monitoring RG)
# ----------------------------------------------------------------------
data "azurerm_resource_group" "rg_monitoring" {
  name     = "rg-monitoring"
}

# ----------------------------------------------------------------------
# Reference existing Log Analytics Workspace
# ----------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "global_workspace" {
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

data "azurerm_network_ddos_protection_plan" "global_shared" {
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}

# VNet Module
module "prod_vnet" {
  source              = "../../../../module/azure/vnet"
  name                = "vnet-prod"
  address_space       = ["10.200.8.0/21"]
  location            = data.azurerm_resource_group.rg_prod.location
  resource_group_name = data.azurerm_resource_group.rg_prod.name

  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id

  # pass LAW id for diagnostics
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id

  tags = local.tags
}