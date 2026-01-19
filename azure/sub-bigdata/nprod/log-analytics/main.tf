locals {
  tags = {
    Purpose     = "bigdata-nprd-law"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_monitor_action_group" "ag" {
  provider            = azurerm.sub_connectivity
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Log Analytics Workspace
module "global_log_analytics" {
  source = "../../../../module/azure/log-analytics-workspace"

  name                = "law-bg-nprod"
  resource_group_name = "rg-bg-nprod"
  location            = "UAE North"

  # Configuration
  sku               = "PerGB2018"
  retention_in_days = 90 # 90 days retention for global
  daily_quota_gb    = 10 # 5 GB daily quota for global
  action_group_id   = data.azurerm_monitor_action_group.ag.id

  # Alert thresholds (passed from root)
  data_cap_threshold               = 90
  query_availability_threshold     = 90
  high_ingestion_alert_sensitivity = "Medium"

  tags = local.tags
}
