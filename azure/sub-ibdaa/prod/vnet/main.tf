locals {
  tags = {
    Purpose     = "ibdaa-prod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# Resource Group for ibdaa Prod
data "azurerm_resource_group" "rg_ibdaa_prod" {
  name = "rg-ibdaa-prod"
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
  name                = "vnet-ibdaa-prod"
  address_space       = ["10.209.0.0/21"]
  location            = data.azurerm_resource_group.rg_ibdaa_prod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name

  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id

  # pass LAW id for diagnostics
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    ddos_attack = { enabled = true, threshold = 0, severity = 0 }
  }

  tags = local.tags
}