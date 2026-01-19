locals {
  tags = {
    Purpose     = "Shared-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_network_ddos_protection_plan" "global_shared" {
  provider            = azurerm.global_shared
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}

data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

module "shared_vnet" {
  source = "../../../../module/azure/vnet"
  
  name                = "vnet-shared"
  location            = "UAE North"
  resource_group_name = "rg-shared"
  address_space       = ["10.203.0.0/21"]

    
  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id

  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id



  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
} 
