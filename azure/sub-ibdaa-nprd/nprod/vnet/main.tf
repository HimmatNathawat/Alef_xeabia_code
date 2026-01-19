#drift check
locals {
  tags = {
    Purpose     = "ibdaa-nprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# Resource Group for ibdaa NProd
data "azurerm_resource_group" "rg_ibdaa_nprod" {
  name = "rg-ibdaa-nprod"
}

# ----------------------------------------------------------------------
# Reference existing Resource Group (monitoring RG)
# ----------------------------------------------------------------------
data "azurerm_resource_group" "rg_monitoring" {
  provider = azurerm.global_shared
  name     = "rg-monitoring"
}

# ----------------------------------------------------------------------
# Reference existing global DDoS Protection Plan
# ----------------------------------------------------------------------
data "azurerm_network_ddos_protection_plan" "global_ddos" {
  provider            = azurerm.global_shared
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}

# ----------------------------------------------------------------------
# Reference existing Action Group for alerts
# ----------------------------------------------------------------------
data "azurerm_monitor_action_group" "alert_action_group" {
  provider            = azurerm.global_shared
  name                = "alert-action-group"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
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
  name                = "vnet-ibdaa-nprod"
  address_space       = ["10.209.8.0/21"]
  location            = data.azurerm_resource_group.rg_ibdaa_nprod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_nprod.name

  # Enable DDoS protection using the existing global plan
  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_ddos.id

  # Enable alerts to match existing VNet DDoS attack alert
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_action_group.id
  alerts = {
    ddos_attack = {
      enabled     = true
      threshold   = 0
      severity    = 0
      frequency   = "PT1M"
      window_size = "PT5M"
    }
  }

  # pass LAW id for diagnostics
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id

  tags = local.tags
}