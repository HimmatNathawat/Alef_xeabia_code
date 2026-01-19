# Redis Monitoring Alerts
# All Redis-specific alerts are defined in this file

locals {
  metric_namespace = "Microsoft.Cache/redis"
}

# Redis CPU Critical Alert
resource "azurerm_monitor_metric_alert" "redis_cpu_critical" {
  count               = var.enable_alerts && try(var.alerts.cpu_critical.enabled, false) ? 1 : 0
  name                = "${azurerm_redis_cache.redis.name}-cpu-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_redis_cache.redis.id]
  description         = "Redis overloaded"
  severity            = try(var.alerts.cpu_critical.severity, 0)
  frequency           = try(var.alerts.cpu_critical.frequency, "PT5M")
  window_size         = try(var.alerts.cpu_critical.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "percentProcessorTime"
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

# Redis CPU High Alert
resource "azurerm_monitor_metric_alert" "redis_cpu_high" {
  count               = var.enable_alerts && try(var.alerts.cpu_high.enabled, false) ? 1 : 0
  name                = "${azurerm_redis_cache.redis.name}-cpu-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_redis_cache.redis.id]
  description         = "Redis CPU high"
  severity            = try(var.alerts.cpu_high.severity, 2)
  frequency           = try(var.alerts.cpu_high.frequency, "PT5M")
  window_size         = try(var.alerts.cpu_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "percentProcessorTime"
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

# Redis Memory Critical Alert
resource "azurerm_monitor_metric_alert" "redis_memory_critical" {
  count               = var.enable_alerts && try(var.alerts.memory_critical.enabled, false) ? 1 : 0
  name                = "${azurerm_redis_cache.redis.name}-memory-critical"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_redis_cache.redis.id]
  description         = "Cache memory exhausted"
  severity            = try(var.alerts.memory_critical.severity, 0)
  frequency           = try(var.alerts.memory_critical.frequency, "PT5M")
  window_size         = try(var.alerts.memory_critical.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "usedmemorypercentage"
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

# Redis Memory High Alert
resource "azurerm_monitor_metric_alert" "redis_memory_high" {
  count               = var.enable_alerts && try(var.alerts.memory_high.enabled, false) ? 1 : 0
  name                = "${azurerm_redis_cache.redis.name}-memory-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_redis_cache.redis.id]
  description         = "Memory filling up"
  severity            = try(var.alerts.memory_high.severity, 2)
  frequency           = try(var.alerts.memory_high.frequency, "PT15M")
  window_size         = try(var.alerts.memory_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "usedmemorypercentage"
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

# Redis Connected Clients High Alert
resource "azurerm_monitor_metric_alert" "redis_connected_clients_high" {
  count               = var.enable_alerts && try(var.alerts.connected_clients_high.enabled, false) ? 1 : 0
  name                = "${azurerm_redis_cache.redis.name}-connected-clients-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_redis_cache.redis.id]
  description         = "Connection limit reached"
  severity            = try(var.alerts.connected_clients_high.severity, 0)
  frequency           = try(var.alerts.connected_clients_high.frequency, "PT5M")
  window_size         = try(var.alerts.connected_clients_high.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "connectedclients"
    aggregation      = "Maximum"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.connected_clients_high.threshold, 65000)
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

# Redis Evicted Keys Alert
resource "azurerm_monitor_metric_alert" "redis_evicted_keys" {
  count               = var.enable_alerts && try(var.alerts.evicted_keys.enabled, false) ? 1 : 0
  name                = "${azurerm_redis_cache.redis.name}-evicted-keys"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_redis_cache.redis.id]
  description         = "Memory pressure causing evictions"
  severity            = try(var.alerts.evicted_keys.severity, 0)
  frequency           = try(var.alerts.evicted_keys.frequency, "PT5M")
  window_size         = try(var.alerts.evicted_keys.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "evictedkeys"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.evicted_keys.threshold, 1000)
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

# Redis Cache Miss High Alert
resource "azurerm_monitor_metric_alert" "redis_cache_miss_high" {
  count               = var.enable_alerts && try(var.alerts.cache_miss_high.enabled, false) ? 1 : 0
  name                = "${azurerm_redis_cache.redis.name}-cache-miss-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_redis_cache.redis.id]
  description         = "Poor cache effectiveness"
  severity            = try(var.alerts.cache_miss_high.severity, 1)
  frequency           = try(var.alerts.cache_miss_high.frequency, "PT15M")
  window_size         = try(var.alerts.cache_miss_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "cachemissrate"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.cache_miss_high.threshold, 50)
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

# Redis Server Load High Alert
resource "azurerm_monitor_metric_alert" "redis_server_load_high" {
  count               = var.enable_alerts && try(var.alerts.server_load_high.enabled, false) ? 1 : 0
  name                = "${azurerm_redis_cache.redis.name}-server-load-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_redis_cache.redis.id]
  description         = "High operation rate"
  severity            = try(var.alerts.server_load_high.severity, 2)
  frequency           = try(var.alerts.server_load_high.frequency, "PT15M")
  window_size         = try(var.alerts.server_load_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "serverLoad"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.server_load_high.threshold, 80)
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

# Redis Cache Latency Alert
resource "azurerm_monitor_metric_alert" "redis_cache_latency" {
  count               = var.enable_alerts && try(var.alerts.cache_latency.enabled, false) ? 1 : 0
  name                = "${azurerm_redis_cache.redis.name}-cache-latency"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_redis_cache.redis.id]
  description         = "Performance degradation"
  severity            = try(var.alerts.cache_latency.severity, 2)
  frequency           = try(var.alerts.cache_latency.frequency, "PT15M")
  window_size         = try(var.alerts.cache_latency.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "cacheLatency"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.cache_latency.threshold, 100)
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

