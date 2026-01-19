locals {
  tags = {
    Purpose     = "prod-infrastructure"
    Owner       = "DevOps Team"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "Terraform"
    Project     = "AKS Migration"
  }
}

data "azurerm_resource_group" "gcc_rg" {
  name = "rg-gcc"
}

data "azurerm_monitor_action_group" "ag" {
  provider            = azurerm.sub_connectivity
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

module "gcc_log_analytics_workspace" {
  source = "../../../../module/azure/log-analytics-workspace"
  name = "gcc-law"
  resource_group_name = data.azurerm_resource_group.gcc_rg.name
  location            = "UAE North"

  # Configuration
  sku               = "PerGB2018"
  retention_in_days = 90 # 90 days retention for global
  daily_quota_gb    = 5 # 5 GB daily quota for global
  action_group_id   = data.azurerm_monitor_action_group.ag.id

  # Alert thresholds (passed from root) 
  data_cap_threshold               = 90
  query_availability_threshold     = 90
  high_ingestion_alert_sensitivity = "Medium"
  tags = local.tags
}