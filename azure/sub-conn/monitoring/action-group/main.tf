locals {
  tags = {
    Purpose     = "alerts-action-group"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Global-Monitoring"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Medium"
    Component   = "action-group"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "rg_monitoring" {
  name = "rg-monitoring"
}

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

# Call the Action Group module
module "alert_actions" {
  source              = "../../../../module/azure/action-group"
  name                = "alert-action-group"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
  short_name          = "AlertAG"

  webhook_receivers = [
    {
      name                    = "SlackWebhook"
      service_uri             = data.azurerm_key_vault_secret.slack_webhook.value
      use_common_alert_schema = true
    }
  ]

  tags = local.tags
}
