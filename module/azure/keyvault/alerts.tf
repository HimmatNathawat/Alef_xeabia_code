# Key Vault Monitoring Alerts
# All Key Vault-specific alerts are defined in this file

locals {
  metric_namespace = "Microsoft.KeyVault/vaults"
}

# Key Vault API Usage High Alert
resource "azurerm_monitor_metric_alert" "keyvault_api_usage_high" {
  count               = var.enable_alerts && try(var.alerts.api_usage_high.enabled, false) ? 1 : 0
  name                = "${azurerm_key_vault.this.name}-api-usage-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_key_vault.this.id]
  description         = "Alert when API hit rate approaches throttle limits"
  severity            = try(var.alerts.api_usage_high.severity, 2)
  frequency           = try(var.alerts.api_usage_high.frequency, "PT15M")
  window_size         = try(var.alerts.api_usage_high.window_size, "PT15M")
  auto_mitigate       = true
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "ServiceApiHit"
    aggregation      = "Count"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.api_usage_high.threshold, 1000)
  }

  action {
    action_group_id = var.action_group_id
  }

  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    ignore_changes = [tags]
  }
}

# Key Vault Latency High Alert
resource "azurerm_monitor_metric_alert" "keyvault_latency_high" {
  count               = var.enable_alerts && try(var.alerts.latency_high.enabled, false) ? 1 : 0
  name                = "${azurerm_key_vault.this.name}-latency-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_key_vault.this.id]
  description         = "Alert when average Key Vault latency exceeds threshold"
  severity            = try(var.alerts.latency_high.severity, 2)
  frequency           = try(var.alerts.latency_high.frequency, "PT15M")
  window_size         = try(var.alerts.latency_high.window_size, "PT15M")
  auto_mitigate       = true
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "ServiceApiLatency"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.latency_high.threshold, 1000)
  }

  action {
    action_group_id = var.action_group_id
  }

  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    ignore_changes = [tags]
  }
}

