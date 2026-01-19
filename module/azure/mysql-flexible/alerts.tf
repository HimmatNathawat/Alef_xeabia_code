# MySQL Monitoring Alerts
# All MySQL-specific alerts are defined in this file

locals {
  # Infer metric namespace based on resource ID (flexibleServers vs servers)
  inferred_metric_namespace = can(regex("/flexibleservers/", lower(azurerm_mysql_flexible_server.this.id))) ? "Microsoft.DBforMySQL/flexibleServers" : "Microsoft.DBforMySQL/servers"
  metric_namespace          = coalesce(try(var.alerts.metric_namespace_override, null), local.inferred_metric_namespace)
}

# MySQL CPU Critical Alert
resource "azurerm_monitor_metric_alert" "mysql_cpu_critical" {
  count               = var.enable_alerts && try(var.alerts.cpu_critical.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-cpu-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "Database CPU overload"
  severity            = try(var.alerts.cpu_critical.severity, 0)
  frequency           = try(var.alerts.cpu_critical.frequency, "PT5M")
  window_size         = try(var.alerts.cpu_critical.window_size, "PT15M")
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

# MySQL CPU High Alert
resource "azurerm_monitor_metric_alert" "mysql_cpu_high" {
  count               = var.enable_alerts && try(var.alerts.cpu_high.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-cpu-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "Database CPU high"
  severity            = try(var.alerts.cpu_high.severity, 2)
  frequency           = try(var.alerts.cpu_high.frequency, "PT5M")
  window_size         = try(var.alerts.cpu_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "cpu_percent"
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

# MySQL Memory Critical Alert
resource "azurerm_monitor_metric_alert" "mysql_memory_critical" {
  count               = var.enable_alerts && try(var.alerts.memory_critical.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-memory-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "Memory exhaustion"
  severity            = try(var.alerts.memory_critical.severity, 0)
  frequency           = try(var.alerts.memory_critical.frequency, "PT5M")
  window_size         = try(var.alerts.memory_critical.window_size, "PT15M")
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

# MySQL Memory High Alert
resource "azurerm_monitor_metric_alert" "mysql_memory_high" {
  count               = var.enable_alerts && try(var.alerts.memory_high.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-memory-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "Memory pressure"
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

# MySQL Storage Critical Alert
resource "azurerm_monitor_metric_alert" "mysql_storage_critical" {
  count               = var.enable_alerts && try(var.alerts.storage_critical.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-storage-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "Storage almost full"
  severity            = try(var.alerts.storage_critical.severity, 0)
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

# MySQL Storage Warning Alert
resource "azurerm_monitor_metric_alert" "mysql_storage_warning" {
  count               = var.enable_alerts && try(var.alerts.storage_warning.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-storage-warning"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "Storage filling up"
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

# MySQL Connection Limit Alert
resource "azurerm_monitor_metric_alert" "mysql_connection_limit" {
  count               = var.enable_alerts && try(var.alerts.connection_limit.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-connection-limit"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "Connection pool exhausted"
  severity            = try(var.alerts.connection_limit.severity, 0)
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

# MySQL Connection High Alert
resource "azurerm_monitor_metric_alert" "mysql_connection_high" {
  count               = var.enable_alerts && try(var.alerts.connection_high.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-connection-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "High connection count"
  severity            = try(var.alerts.connection_high.severity, 2)
  frequency           = try(var.alerts.connection_high.frequency, "PT15M")
  window_size         = try(var.alerts.connection_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "active_connections"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.connection_high.threshold, 80)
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

# MySQL IOPS High Alert
resource "azurerm_monitor_metric_alert" "mysql_iops_high" {
  count               = var.enable_alerts && try(var.alerts.iops_high.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-iops-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "I/O bottleneck"
  severity            = try(var.alerts.iops_high.severity, 2)
  frequency           = try(var.alerts.iops_high.frequency, "PT15M")
  window_size         = try(var.alerts.iops_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "io_consumption_percent"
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

# MySQL Deadlocks Alert
resource "azurerm_monitor_metric_alert" "mysql_deadlocks" {
  count               = var.enable_alerts && try(var.alerts.deadlocks.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-deadlocks"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "High number of deadlocks detected"
  severity            = try(var.alerts.deadlocks.severity, 1)
  frequency           = try(var.alerts.deadlocks.frequency, "PT5M")
  window_size         = try(var.alerts.deadlocks.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "lock_deadlocks"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.deadlocks.threshold, 10)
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

# MySQL Slow Queries Alert
resource "azurerm_monitor_metric_alert" "mysql_slow_queries" {
  count               = var.enable_alerts && try(var.alerts.slow_queries.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-slow-queries"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "Query performance issues"
  severity            = try(var.alerts.slow_queries.severity, 2)
  frequency           = try(var.alerts.slow_queries.frequency, "PT15M")
  window_size         = try(var.alerts.slow_queries.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "slow_queries"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.slow_queries.threshold, 100)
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

# MySQL Replication Lag Alert
resource "azurerm_monitor_metric_alert" "mysql_replication_lag" {
  count               = var.enable_alerts && try(var.alerts.replication_lag.enabled, false) ? 1 : 0
  name                = "${azurerm_mysql_flexible_server.this.name}-replication-lag"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_mysql_flexible_server.this.id]
  description         = "Replica falling behind"
  severity            = try(var.alerts.replication_lag.severity, 0)
  frequency           = try(var.alerts.replication_lag.frequency, "PT5M")
  window_size         = try(var.alerts.replication_lag.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "replication_lag"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.replication_lag.threshold, 30)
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

