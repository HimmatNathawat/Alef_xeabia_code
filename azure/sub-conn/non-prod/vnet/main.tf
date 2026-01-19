locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "rg_monitoring" {
  name     = "rg-monitoring"
}

data "azurerm_network_ddos_protection_plan" "global_shared" {
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}
# ----------------------------------------------------------------------
# Reference existing Log Analytics Workspace
# ----------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "global_workspace" {
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}


module "nprod_vnet" {
  source = "../../../../module/azure/vnet"
  
  name                = "vnet-nprod"
  location            = "UAE North"
  resource_group_name = "rg-nprod"
  address_space       = ["10.200.0.0/21"]
  
  enable_ddos_protection = true
  use_global_ddos_plan   = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id
  global_ddos_plan_id        = data.azurerm_network_ddos_protection_plan.global_shared.id
  tags = merge(local.tags, {
    Purpose = "virtual-network-connectivity"
    Environment = "nprod-vnet"
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
} 