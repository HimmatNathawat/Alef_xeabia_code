locals {
  tags = {
    Purpose     = "security-vnet"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production-Security"
    Data        = "PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "rg_monitoring" {
  name     = "rg-monitoring"
}

data "azurerm_log_analytics_workspace" "global_workspace" {
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}
data "azurerm_network_ddos_protection_plan" "global_shared" {
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}

module "security_vnet" {
  source = "../../../../module/azure/vnet"
  
  name                = "vnet-sec"
  location            = "UAE North"
  resource_group_name = "rg-security"
  address_space       = ["10.200.24.0/21"]

  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
} 
