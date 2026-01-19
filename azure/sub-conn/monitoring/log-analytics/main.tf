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

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Log Analytics Workspace
module "global_log_analytics" {
  source = "../../../../module/azure/log-analytics-workspace"
  
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  location            = "UAE North"
  
  # Configuration
  sku                 = "PerGB2018"
  retention_in_days   = 90  # 90 days retention for global
  # daily_quota_gb is not set (unlimited, -1 in Azure)
  
  # Alert configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id
  
  alerts = {
    data_cap = {
      enabled    = true
      threshold  = 90
      severity   = 2
      frequency  = "PT1H"
      window_size = "PT1H"
    }
    query_failures = {
      enabled        = true
      threshold      = 90
      severity       = 2
      frequency      = "PT30M"
      window_duration = "PT30M"
    }
    high_ingestion_rate = {
      enabled    = true
      sensitivity = "Medium"
      severity   = 2
      frequency  = "PT1H"
      window_size = "PT1H"
    }
  }
  
  tags = local.tags
}
