# Web App Monitoring Alerts
# All Web App-specific alerts are defined in this file

locals {
  # Determine metric namespace based on whether slots are used
  metric_namespace = var.slot_ids != null && length(var.slot_ids) > 0 ? "Microsoft.Web/sites/slots" : "Microsoft.Web/sites"
  # Determine scopes based on whether slots are used
  alert_scopes = var.slot_ids != null && length(var.slot_ids) > 0 ? var.slot_ids : [azurerm_linux_web_app.app.id]
}

# Web App HealthCheckStatus Alert
# AMBA supports HealthCheckStatus under slot metrics
resource "azurerm_monitor_metric_alert" "health_check_status" {
  count               = var.enable_alerts && try(var.alerts.health_check_status.enabled, false) ? 1 : 0
  name                = "${var.app_name}-healthcheckstatus-alert"
  resource_group_name = var.resource_group_name
  scopes              = local.alert_scopes
  description         = try(var.alerts.health_check_status.description, "Health check status alert for Web App")
  severity            = try(var.alerts.health_check_status.severity, 1)
  frequency           = try(var.alerts.health_check_status.frequency, "PT1M")
  window_size         = try(var.alerts.health_check_status.window_size, "PT5M")
  auto_mitigate        = try(var.alerts.health_check_status.auto_mitigate, true)
  enabled             = true
  tags                = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "HealthCheckStatus"
    aggregation      = try(var.alerts.health_check_status.aggregation, "Average")
    operator         = try(var.alerts.health_check_status.operator, "LessThan")
    threshold        = try(var.alerts.health_check_status.threshold, 1)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# CpuTime Alert - For WebApps only
# The amount of CPU consumed by the app, in seconds
resource "azurerm_monitor_metric_alert" "cpu_time" {
  count               = var.enable_alerts && try(var.alerts.cpu_time.enabled, false) ? 1 : 0
  name                = "${var.app_name}-cputime-alert"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_linux_web_app.app.id]
  description         = try(var.alerts.cpu_time.description, "CPU time alert for Web App")
  severity            = try(var.alerts.cpu_time.severity, 2)
  frequency           = try(var.alerts.cpu_time.frequency, "PT1M")
  window_size         = try(var.alerts.cpu_time.window_size, "PT5M")
  auto_mitigate       = try(var.alerts.cpu_time.auto_mitigate, true)
  enabled             = true
  tags                = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  criteria {
    metric_namespace = "Microsoft.Web/sites"
    metric_name      = "CpuTime"
    aggregation      = try(var.alerts.cpu_time.aggregation, "Total")
    operator         = try(var.alerts.cpu_time.operator, "GreaterThan")
    threshold        = try(var.alerts.cpu_time.threshold, 1800)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# AverageMemoryWorkingSet Alert - For slots (or main app if no slots)
# The average amount of memory used by the app, in megabytes (MiB)
resource "azurerm_monitor_metric_alert" "average_memory_working_set" {
  count               = var.enable_alerts && try(var.alerts.average_memory_working_set.enabled, false) ? 1 : 0
  name                = "${var.app_name}-averagememoryworkingset-alert"
  resource_group_name = var.resource_group_name
  scopes              = local.alert_scopes
  description         = try(var.alerts.average_memory_working_set.description, "Average memory working set alert for Web App")
  severity            = try(var.alerts.average_memory_working_set.severity, 2)
  frequency           = try(var.alerts.average_memory_working_set.frequency, "PT1M")
  window_size         = try(var.alerts.average_memory_working_set.window_size, "PT5M")
  auto_mitigate       = try(var.alerts.average_memory_working_set.auto_mitigate, true)
  enabled             = true
  tags                = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "AverageMemoryWorkingSet"
    aggregation      = try(var.alerts.average_memory_working_set.aggregation, "Average")
    operator         = try(var.alerts.average_memory_working_set.operator, "GreaterThan")
    threshold        = try(var.alerts.average_memory_working_set.threshold, 1000)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}
