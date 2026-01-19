# Storage Account Monitoring Alerts
# All Storage Account-specific alerts are defined in this file

locals {
  metric_namespace = "Microsoft.Storage/storageAccounts"
}

# Storage Account Unavailable Alert
resource "azurerm_monitor_metric_alert" "storage_unavailable" {
  count               = var.enable_alerts && try(var.alerts.unavailable.enabled, false) ? 1 : 0
  name                = "${azurerm_storage_account.storage_account.name}-unavailable"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_storage_account.storage_account.id]
  description         = "Storage service down"
  severity            = try(var.alerts.unavailable.severity, 0)
  frequency           = try(var.alerts.unavailable.frequency, "PT5M")
  window_size         = try(var.alerts.unavailable.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "Availability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.unavailable.threshold, 99)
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

# Storage Account Capacity Critical Alert
resource "azurerm_monitor_metric_alert" "storage_capacity_critical" {
  count               = var.enable_alerts && try(var.alerts.capacity_critical.enabled, false) ? 1 : 0
  name                = "${azurerm_storage_account.storage_account.name}-capacity-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_storage_account.storage_account.id]
  description         = "Storage almost full (> 90% of capacity)"
  severity            = try(var.alerts.capacity_critical.severity, 1)
  frequency           = try(var.alerts.capacity_critical.frequency, "PT1H")
  window_size         = try(var.alerts.capacity_critical.window_size, "PT1H")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "UsedCapacity"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.capacity_critical.threshold, 90)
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

# Storage Account Capacity Warning Alert
resource "azurerm_monitor_metric_alert" "storage_capacity_warning" {
  count               = var.enable_alerts && try(var.alerts.capacity_warning.enabled, false) ? 1 : 0
  name                = "${azurerm_storage_account.storage_account.name}-capacity-warning"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_storage_account.storage_account.id]
  description         = "Storage filling up (> 80% of capacity)"
  severity            = try(var.alerts.capacity_warning.severity, 2)
  frequency           = try(var.alerts.capacity_warning.frequency, "PT1H")
  window_size         = try(var.alerts.capacity_warning.window_size, "PT1H")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "UsedCapacity"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.capacity_warning.threshold, 80)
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

# Storage Account Latency High Alert
resource "azurerm_monitor_metric_alert" "storage_latency_high" {
  count               = var.enable_alerts && try(var.alerts.latency_high.enabled, false) ? 1 : 0
  name                = "${azurerm_storage_account.storage_account.name}-latency-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_storage_account.storage_account.id]
  description         = "Performance issues - E2E latency exceeds threshold"
  severity            = try(var.alerts.latency_high.severity, 2)
  frequency           = try(var.alerts.latency_high.frequency, "PT15M")
  window_size         = try(var.alerts.latency_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "SuccessE2ELatency"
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

# Storage Account Transaction Volume Alert (Dynamic)
resource "azurerm_monitor_metric_alert" "storage_transaction_volume" {
  count               = var.enable_alerts && try(var.alerts.transaction_volume.enabled, false) ? 1 : 0
  name                = "${azurerm_storage_account.storage_account.name}-transaction-volume"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_storage_account.storage_account.id]
  description         = "Abnormal activity"
  severity            = try(var.alerts.transaction_volume.severity, 2)
  frequency           = try(var.alerts.transaction_volume.frequency, "PT15M")
  window_size         = try(var.alerts.transaction_volume.window_size, "PT15M")
  enabled             = true

  dynamic_criteria {
    metric_namespace  = local.metric_namespace
    metric_name       = "Transactions"
    aggregation       = "Total"
    operator          = "GreaterThan"
    alert_sensitivity = try(var.alerts.transaction_volume.alert_sensitivity, "Medium")

    evaluation_total_count   = try(var.alerts.transaction_volume.evaluation_total_count, 4)
    evaluation_failure_count = try(var.alerts.transaction_volume.evaluation_failure_count, 2)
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

