# PostgreSQL Monitoring Alerts
# All PostgreSQL-specific alerts are defined in this file

locals {
  metric_namespace = "Microsoft.DBforPostgreSQL/flexibleServers"
}

# PostgreSQL CPU Critical Alert
resource "azurerm_monitor_metric_alert" "postgresql_cpu_critical" {
  count               = var.enable_alerts && try(var.alerts.cpu_critical.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-cpu-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Database CPU overload - CPU usage > threshold"
  severity            = try(var.alerts.cpu_critical.severity, 1)
  frequency           = try(var.alerts.cpu_critical.frequency, "PT5M")
  window_size         = try(var.alerts.cpu_critical.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "cpu_percent"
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

# PostgreSQL CPU High Alert
resource "azurerm_monitor_metric_alert" "postgresql_cpu_high" {
  count               = var.enable_alerts && try(var.alerts.cpu_high.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-cpu-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Database CPU overload - CPU usage > threshold"
  severity            = try(var.alerts.cpu_high.severity, 2)
  frequency           = try(var.alerts.cpu_high.frequency, "PT5M")
  window_size         = try(var.alerts.cpu_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "cpu_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.cpu_high.threshold, 75)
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

# PostgreSQL Memory Critical Alert
resource "azurerm_monitor_metric_alert" "postgresql_memory_critical" {
  count               = var.enable_alerts && try(var.alerts.memory_critical.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-memory-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Memory exhaustion - Memory usage > threshold"
  severity            = try(var.alerts.memory_critical.severity, 1)
  frequency           = try(var.alerts.memory_critical.frequency, "PT5M")
  window_size         = try(var.alerts.memory_critical.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "memory_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.memory_critical.threshold, 95)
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

# PostgreSQL Memory High Alert
resource "azurerm_monitor_metric_alert" "postgresql_memory_high" {
  count               = var.enable_alerts && try(var.alerts.memory_high.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-memory-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Memory exhaustion - Memory usage > threshold"
  severity            = try(var.alerts.memory_high.severity, 2)
  frequency           = try(var.alerts.memory_high.frequency, "PT5M")
  window_size         = try(var.alerts.memory_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "memory_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.memory_high.threshold, 85)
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

# PostgreSQL Storage Critical Alert
resource "azurerm_monitor_metric_alert" "postgresql_storage_critical" {
  count               = var.enable_alerts && try(var.alerts.storage_critical.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-storage-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Storage almost full - Storage usage > threshold"
  severity            = try(var.alerts.storage_critical.severity, 1)
  frequency           = try(var.alerts.storage_critical.frequency, "PT5M")
  window_size         = try(var.alerts.storage_critical.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "storage_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.storage_critical.threshold, 90)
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

# PostgreSQL Storage Warning Alert
resource "azurerm_monitor_metric_alert" "postgresql_storage_warning" {
  count               = var.enable_alerts && try(var.alerts.storage_warning.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-storage-warning"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Storage almost full - Storage usage > threshold"
  severity            = try(var.alerts.storage_warning.severity, 2)
  frequency           = try(var.alerts.storage_warning.frequency, "PT15M")
  window_size         = try(var.alerts.storage_warning.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "storage_percent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.storage_warning.threshold, 80)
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

# PostgreSQL Connection Limit Alert
resource "azurerm_monitor_metric_alert" "postgresql_connection_limit" {
  count               = var.enable_alerts && try(var.alerts.connection_limit.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-connection-limit"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Connection exhaustion - Active connections > threshold"
  severity            = try(var.alerts.connection_limit.severity, 1)
  frequency           = try(var.alerts.connection_limit.frequency, "PT5M")
  window_size         = try(var.alerts.connection_limit.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "active_connections"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.connection_limit.threshold, 90)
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

# PostgreSQL Server Down Alert
resource "azurerm_monitor_metric_alert" "postgresql_server_down" {
  count               = var.enable_alerts && try(var.alerts.server_down.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-server-down"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Database unavailable - Server status is unavailable"
  severity            = try(var.alerts.server_down.severity, 0)
  frequency           = try(var.alerts.server_down.frequency, "PT5M")
  window_size         = try(var.alerts.server_down.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "active_connections"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.server_down.threshold, 1)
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

# PostgreSQL IOPS High Alert
resource "azurerm_monitor_metric_alert" "postgresql_iops_high" {
  count               = var.enable_alerts && try(var.alerts.iops_high.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-iops-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "I/O bottleneck - IOPS Usage > threshold"
  severity            = try(var.alerts.iops_high.severity, 2)
  frequency           = try(var.alerts.iops_high.frequency, "PT5M")
  window_size         = try(var.alerts.iops_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "iops"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.iops_high.threshold, 80)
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

# PostgreSQL Failed Connections Alert
resource "azurerm_monitor_metric_alert" "postgresql_failed_connections" {
  count               = var.enable_alerts && try(var.alerts.failed_connections.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-failed-connections"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Authentication/connection issues - Failed connections > threshold"
  severity            = try(var.alerts.failed_connections.severity, 1)
  frequency           = try(var.alerts.failed_connections.frequency, "PT5M")
  window_size         = try(var.alerts.failed_connections.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "connections_failed"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.failed_connections.threshold, 100)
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

# PostgreSQL Long Running Queries Alert
resource "azurerm_monitor_metric_alert" "postgresql_long_running_queries" {
  count               = var.enable_alerts && try(var.alerts.long_running_queries.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-long-running-queries"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Query optimization needed - Long transactions > threshold"
  severity            = try(var.alerts.long_running_queries.severity, 2)
  frequency           = try(var.alerts.long_running_queries.frequency, "PT5M")
  window_size         = try(var.alerts.long_running_queries.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "longest_transaction_time_sec"
    aggregation      = "Maximum"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.long_running_queries.threshold, 900)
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

# PostgreSQL Replication Lag Alert
resource "azurerm_monitor_metric_alert" "postgresql_replication_lag" {
  count               = var.enable_alerts && try(var.alerts.replication_lag.enabled, false) ? 1 : 0
  name                = "${azurerm_postgresql_flexible_server.this.name}-replication-lag"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_postgresql_flexible_server.this.id]
  description         = "Replication lag > threshold"
  severity            = try(var.alerts.replication_lag.severity, 1)
  frequency           = try(var.alerts.replication_lag.frequency, "PT5M")
  window_size         = try(var.alerts.replication_lag.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "physical_replication_delay_in_bytes"
    aggregation      = "Maximum"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.replication_lag.threshold, 300)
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

