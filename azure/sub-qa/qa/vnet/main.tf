locals {
  tags = {
    Purpose     = "qa-infrastructure"
    Owner       = "alef"
    Build       = "IAC"
    Environment = "QA"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
    Cost_Center = "QA001"
  }
}

module "vnet" {
  source                     = "../../../../module/azure/vnet"
  name                       = "vnet-qa"
  address_space              = ["10.206.0.0/21"]
  location                   = "UAE North"
  resource_group_name        = "rg-qa"
  enable_ddos_protection     = true
  use_global_ddos_plan       = true
  global_ddos_plan_id        = data.azurerm_network_ddos_protection_plan.global_shared.id
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    ddos_attack = { enabled = true, threshold = 0, severity = 0 }
  }

  tags = local.tags
}




