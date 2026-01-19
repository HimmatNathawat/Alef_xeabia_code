locals {
  tags = {
    Purpose     = "devops"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_network_ddos_protection_plan" "global_shared" {
  provider            = azurerm.global
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}

module "devops_vnet" {
  source = "../../../../module/azure/vnet"
  
  name                = "vnet-devops"
  location            = "UAE North"
  resource_group_name = "rg-devops"
  address_space       = ["10.217.0.0/21"]
  
  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id

  tags = local.tags
} 
