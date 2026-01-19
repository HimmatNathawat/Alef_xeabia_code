# Log Analytics Workspace for Non-Production Environment
# This workspace will collect logs from Key Vault, MySQL, and other Azure resources

locals {
  tags = {
    Purpose     = "global-monitoring"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Global"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Medium"
    Component   = "log-analytics"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_monitor_action_group" "ag" {
  provider            = azurerm.connectivity
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Log Analytics Workspace
module "ibdaa_nprd_log_analytics" {
  source = "../../../../module/azure/log-analytics-workspace"
  
  name                = "law-ibdaa-nprod"
  resource_group_name = "rg-ibdaa-nprod"
  location            = "UAE North"
  
  # Configuration
  sku                 = "PerGB2018"
  retention_in_days   = 90  # 90 days retention for global
  daily_quota_gb      = 5   # 5 GB daily quota for global
  action_group_id = data.azurerm_monitor_action_group.ag.id
  
  tags = local.tags
}
