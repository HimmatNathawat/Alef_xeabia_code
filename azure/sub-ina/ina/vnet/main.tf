locals {
  tags = {
    Purpose     = "IDN-vnet"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production-IDN"
    Data        = "PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_network_ddos_protection_plan" "global_shared" {
  provider            = azurerm.global_shared
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}

data "azurerm_log_analytics_workspace" "log_analytics_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}
module "idn_vnet" {
  source = "../../../../module/azure/vnet"
  
  name                = "vnet-idn"
  location            = "indonesiacentral"
  resource_group_name = "rg-idn"
  address_space       = ["10.204.0.0/21"]

    
  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.log_analytics_workspace.id


  tags = local.tags
} 
