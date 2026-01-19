locals {
  tags = {
    Purpose     = "INA-fw-vnet"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production-INA"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}


data "azurerm_resource_group" "rg_monitoring" {
  name     = "rg-monitoring"
}

data "azurerm_log_analytics_workspace" "global_law" {
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}
data "azurerm_network_ddos_protection_plan" "global_shared" {
  name                = "global-ddos-protection-plan"
  resource_group_name = "global-shared"
}

module "ina_fw_vnet" {
  source = "../../../../module/azure/vnet"
  
  name                = "vnet-ina"
  location            = "indonesiacentral"
  resource_group_name = "rg-ina"
  address_space       = ["10.200.16.0/21"]

    
  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = data.azurerm_network_ddos_protection_plan.global_shared.id
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_law.id

  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
} 
