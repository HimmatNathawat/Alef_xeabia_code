locals {
  tags = {
    Purpose     = "connectivity-infrastructure-itops"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "rg_conn_itops_nprod" {
  name = "rg-conn-itops-nprod"
}

# Resource Group for monitoring (global shared)
data "azurerm_resource_group" "rg_monitoring" {
  name = "rg-monitoring"
  provider = azurerm.global_shared
}

# ----------------------------------------------------------------------
# Reference existing Log Analytics Workspace
# ----------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

data "azurerm_network_ddos_protection_plan" "global_shared" {
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
  provider            = azurerm.global_shared
}

module "itops_conn_nprod_vnet" {
  source = "../../../../module/azure/vnet"
  
  name                = "vnet-conn-itops-nprod"
  location            = data.azurerm_resource_group.rg_conn_itops_nprod.location
  resource_group_name = data.azurerm_resource_group.rg_conn_itops_nprod.name
  address_space       = ["10.213.8.0/21"]
  
  enable_ddos_protection = true
  use_global_ddos_plan   = true

  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id

  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}
