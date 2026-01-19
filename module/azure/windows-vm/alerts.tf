# VM Monitoring Alerts
# All VM-specific alerts are defined in this file

locals {
  metric_namespace = "Microsoft.Compute/virtualMachines"
}

# VM CPU Critical Alert
resource "azurerm_monitor_metric_alert" "vm_cpu_critical" {
  for_each            = var.enable_alerts && try(var.alerts.cpu_critical.enabled, false) ? var.vms : {}
  name                = "${each.key}-cpu-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_windows_virtual_machine.vm[each.key].id]
  description         = "CPU usage critically high"
  severity            = try(var.alerts.cpu_critical.severity, 1)
  frequency           = try(var.alerts.cpu_critical.frequency, "PT1M")
  window_size         = try(var.alerts.cpu_critical.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.cpu_critical.threshold, 90)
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

# VM CPU High Alert
resource "azurerm_monitor_metric_alert" "vm_cpu_high" {
  for_each            = var.enable_alerts && try(var.alerts.cpu_high.enabled, false) ? var.vms : {}
  name                = "${each.key}-cpu-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_windows_virtual_machine.vm[each.key].id]
  description         = "High CPU usage sustained"
  severity            = try(var.alerts.cpu_high.severity, 2)
  frequency           = try(var.alerts.cpu_high.frequency, "PT5M")
  window_size         = try(var.alerts.cpu_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.cpu_high.threshold, 80)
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

# VM Memory Critical Alert
resource "azurerm_monitor_metric_alert" "vm_memory_critical" {
  for_each            = var.enable_alerts && try(var.alerts.memory_critical.enabled, false) ? var.vms : {}
  name                = "${each.key}-memory-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_windows_virtual_machine.vm[each.key].id]
  description         = "Memory critically low"
  severity            = try(var.alerts.memory_critical.severity, 1)
  frequency           = try(var.alerts.memory_critical.frequency, "PT1M")
  window_size         = try(var.alerts.memory_critical.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "Available Memory Bytes"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.memory_critical.threshold, 1073741824)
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

# VM Memory Warning Alert
resource "azurerm_monitor_metric_alert" "vm_memory_warning" {
  for_each            = var.enable_alerts && try(var.alerts.memory_warning.enabled, false) ? var.vms : {}
  name                = "${each.key}-memory-warning"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_windows_virtual_machine.vm[each.key].id]
  description         = "Memory is low"
  severity            = try(var.alerts.memory_warning.severity, 2)
  frequency           = try(var.alerts.memory_warning.frequency, "PT5M")
  window_size         = try(var.alerts.memory_warning.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "Available Memory Bytes"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.memory_warning.threshold, 2147483648)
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

# VM Disk IOPS High Alert
resource "azurerm_monitor_metric_alert" "vm_disk_iops_high" {
  for_each            = var.enable_alerts && try(var.alerts.disk_iops_high.enabled, false) ? var.vms : {}
  name                = "${each.key}-disk-iops-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_windows_virtual_machine.vm[each.key].id]
  description         = "High disk read/write operations"
  severity            = try(var.alerts.disk_iops_high.severity, 2)
  frequency           = try(var.alerts.disk_iops_high.frequency, "PT1M")
  window_size         = try(var.alerts.disk_iops_high.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "Disk Read Operations/Sec"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.disk_iops_high.threshold, 1000)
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

# VM Not Responding Alert
resource "azurerm_monitor_metric_alert" "vm_not_responding" {
  for_each            = var.enable_alerts && try(var.alerts.not_responding.enabled, false) ? var.vms : {}
  name                = "${each.key}-not-responding"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_windows_virtual_machine.vm[each.key].id]
  description         = "VM availability is degraded"
  severity            = try(var.alerts.not_responding.severity, 1)
  frequency           = try(var.alerts.not_responding.frequency, "PT1M")
  window_size         = try(var.alerts.not_responding.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "VmAvailabilityMetric"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.not_responding.threshold, 0.5)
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

# VM Application Failure Alert
resource "azurerm_monitor_metric_alert" "vm_application_failure" {
  for_each            = var.enable_alerts && try(var.alerts.application_failure.enabled, false) ? var.vms : {}
  name                = "${each.key}-application-failure"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_windows_virtual_machine.vm[each.key].id]
  description         = "Service/Process maybe not responding (very low network out)"
  severity            = try(var.alerts.application_failure.severity, 1)
  frequency           = try(var.alerts.application_failure.frequency, "PT1M")
  window_size         = try(var.alerts.application_failure.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "Network Out Total"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.application_failure.threshold, 1000)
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

# VM Unexpected Shutdown Alert (Activity Log)
# Scoped to individual VMs to prevent false positives from other VMs in the subscription
resource "azurerm_monitor_activity_log_alert" "vm_unexpected_shutdown" {
  for_each            = var.enable_alerts && try(var.alerts.unexpected_shutdown.enabled, false) ? var.vms : {}
  name                = "${each.key}-unexpected-shutdown"
  description         = "Triggered when VM is unexpectedly stopped or deallocated"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_windows_virtual_machine.vm[each.key].id]
  location            = "global"

  criteria {
    category       = "Administrative"
    operation_name = "Microsoft.Compute/virtualMachines/deallocate/action"
    resource_id    = azurerm_windows_virtual_machine.vm[each.key].id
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

