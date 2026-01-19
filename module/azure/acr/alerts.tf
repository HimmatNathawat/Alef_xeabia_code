# ACR Monitoring Alerts
# All ACR-specific alerts are defined in this file

# ACR Storage High Alert
resource "azurerm_monitor_metric_alert" "acr_storage_high" {
  count               = var.enable_alerts && try(var.alerts.storage_high.enabled, false) ? 1 : 0
  name                = "${azurerm_container_registry.acr.name}-storage-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_container_registry.acr.id]
  description         = "Registry storage high - Storage used > threshold"
  severity            = try(var.alerts.storage_high.severity, 2)
  frequency           = try(var.alerts.storage_high.frequency, "PT15M")
  window_size         = try(var.alerts.storage_high.window_size, "PT1H")
  enabled             = true

  criteria {
    metric_namespace = "Microsoft.ContainerRegistry/registries"
    metric_name      = "StorageUsed"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.storage_high.threshold, 80)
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

