# ----------------------------------------------------------------------
# Tags applied to all resources
# ----------------------------------------------------------------------
locals {
  tags = {
    Purpose     = "logic-app"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Global"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Medium"
    Component   = "logic-app"
    ModifiedBy  = "Terraform"
  }
}

# ----------------------------------------------------------------------
# Reference existing Resource Group (monitoring RG)
# ----------------------------------------------------------------------
data "azurerm_resource_group" "rg_monitoring" {
  name = "rg-monitoring"
}

# ----------------------------------------------------------------------
# Reference existing Log Analytics Workspace
# ----------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "global_workspace" {
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

# ----------------------------------------------------------------------
# Reference existing Key Vault And Secret
# ----------------------------------------------------------------------
data "azurerm_resource_group" "rg_nprd" {
  provider = azurerm.kv
  name     = "rg-nprd"
}

data "azurerm_key_vault" "kv" {
  provider            = azurerm.kv
  name                = "kv-nprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_key_vault_secret" "slack_webhook" {
  provider     = azurerm.kv
  name         = "slack-webhook"
  key_vault_id = data.azurerm_key_vault.kv.id
}

# ----------------------------------------------------------------------
# Slack Alerts Logic App Module (Consumption)
# ----------------------------------------------------------------------
module "slack_alerts_logicapp" {
  source = "../../../../module/azure/logic-app"  # adjust path to your module

  # Required variables
  location                   = data.azurerm_resource_group.rg_monitoring.location
  resource_group_name        = data.azurerm_resource_group.rg_monitoring.name
  logicapp_name              = "lapp-nprd-slack"
  slack_webhook_url          = data.azurerm_key_vault_secret.slack_webhook.value
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id

  # Tags
  tags = local.tags
}
