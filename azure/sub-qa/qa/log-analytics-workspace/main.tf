locals {
  tags = {
    Purpose     = "qa-infrastructure"
    Owner       = "DevOps Team"
    Build       = "IAC"
    Environment = "QA"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "Terraform"
    Project     = "AKS Migration"
  }
}

data "azurerm_resource_group" "qa_rg" {
  name = "rg-qa"
}

data "azurerm_monitor_action_group" "ag" {
  provider            = azurerm.connectivity
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

module "qa_log_analytics_workspace" {
  source = "../../../../module/azure/log-analytics-workspace"
  name                = "law-qa"
  resource_group_name = data.azurerm_resource_group.qa_rg.name
  location            = data.azurerm_resource_group.qa_rg.location

  # Configuration
  sku               = "PerGB2018"
  retention_in_days = 90 # 90 days retention for QA
  daily_quota_gb    = 5  # 5 GB daily quota for QA
  action_group_id   = data.azurerm_monitor_action_group.ag.id

  # Alert thresholds (passed from root)
  data_cap_threshold               = 90
  query_availability_threshold     = 90
  high_ingestion_alert_sensitivity = "Medium"
  tags                             = local.tags
}