# Function App Monitoring Alerts
# All Function App-specific alerts are defined in this file

locals {
  metric_namespace = "Microsoft.Web/sites"
}

# Function App Down Alert
resource "azurerm_monitor_metric_alert" "function_app_down" {
  count               = var.enable_alerts && try(var.alerts.app_down.enabled, false) ? 1 : 0
  name                = "${azurerm_linux_function_app.function.name}-app-down"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_linux_function_app.function.id]
  description         = "Application error spike"
  severity            = try(var.alerts.app_down.severity, 1)
  frequency           = try(var.alerts.app_down.frequency, "PT5M")
  window_size         = try(var.alerts.app_down.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "Http5xx"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.app_down.threshold, 10)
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

# Function App Memory OOM Alert
resource "azurerm_monitor_metric_alert" "function_app_memory_oom" {
  count               = var.enable_alerts && try(var.alerts.memory_oom.enabled, false) ? 1 : 0
  name                = "${azurerm_linux_function_app.function.name}-memory-oom"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_linux_function_app.function.id]
  description         = "Memory exhaustion"
  severity            = try(var.alerts.memory_oom.severity, 1)
  frequency           = try(var.alerts.memory_oom.frequency, "PT5M")
  window_size         = try(var.alerts.memory_oom.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "AverageMemoryWorkingSet"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.memory_oom.threshold, 90)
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

# Function Timeout Alert
resource "azurerm_monitor_metric_alert" "function_timeout" {
  count               = var.enable_alerts && try(var.alerts.timeout.enabled, false) ? 1 : 0
  name                = "${azurerm_linux_function_app.function.name}-timeout"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_linux_function_app.function.id]
  description         = "Long-running functions"
  severity            = try(var.alerts.timeout.severity, 1)
  frequency           = try(var.alerts.timeout.frequency, "PT5M")
  window_size         = try(var.alerts.timeout.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "HttpResponseTime"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.timeout.threshold, 30000)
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

# Function Throttling Alert
resource "azurerm_monitor_metric_alert" "function_throttling" {
  count               = var.enable_alerts && try(var.alerts.throttling.enabled, false) ? 1 : 0
  name                = "${azurerm_linux_function_app.function.name}-throttling"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_linux_function_app.function.id]
  description         = "Rate limiting active"
  severity            = try(var.alerts.throttling.severity, 2)
  frequency           = try(var.alerts.throttling.frequency, "PT15M")
  window_size         = try(var.alerts.throttling.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "Http4xx"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.throttling.threshold, 100)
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

# Function Response Time High Alert
resource "azurerm_monitor_metric_alert" "function_response_time_high" {
  count               = var.enable_alerts && try(var.alerts.response_time_high.enabled, false) ? 1 : 0
  name                = "${azurerm_linux_function_app.function.name}-response-time-high"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_linux_function_app.function.id]
  description         = "Performance degradation"
  severity            = try(var.alerts.response_time_high.severity, 2)
  frequency           = try(var.alerts.response_time_high.frequency, "PT15M")
  window_size         = try(var.alerts.response_time_high.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "HttpResponseTime"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.response_time_high.threshold, 2000)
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

# Function Queue Backlog Alert
resource "azurerm_monitor_metric_alert" "function_queue_backlog" {
  count               = var.enable_alerts && try(var.alerts.queue_backlog.enabled, false) ? 1 : 0
  name                = "${azurerm_linux_function_app.function.name}-queue-backlog"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_linux_function_app.function.id]
  description         = "Processing delay"
  severity            = try(var.alerts.queue_backlog.severity, 2)
  frequency           = try(var.alerts.queue_backlog.frequency, "PT15M")
  window_size         = try(var.alerts.queue_backlog.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "RequestsInApplicationQueue"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.queue_backlog.threshold, 100)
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

# Application Insights Exception Rate Alert
resource "azurerm_monitor_metric_alert" "exception_rate" {
  count               = var.enable_alerts && var.application_insights_enabled && try(var.alerts.exception_rate.enabled, false) ? 1 : 0
  name                = "${var.application_insights_name}-exception-rate"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_application_insights.app_insights[0].id]
  description         = "High error rate"
  severity            = try(var.alerts.exception_rate.severity, 1)
  frequency           = try(var.alerts.exception_rate.frequency, "PT5M")
  window_size         = try(var.alerts.exception_rate.window_size, "PT5M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "microsoft.insights/components"
    metric_name      = "exceptions/count"
    aggregation      = "Count"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.exception_rate.threshold, 10)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# Application Insights Dependency Failures Alert
resource "azurerm_monitor_metric_alert" "dependency_failures" {
  count               = var.enable_alerts && var.application_insights_enabled && try(var.alerts.dependency_failures.enabled, false) ? 1 : 0
  name                = "${var.application_insights_name}-dependency-failures"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_application_insights.app_insights[0].id]
  description         = "External service issues"
  severity            = try(var.alerts.dependency_failures.severity, 1)
  frequency           = try(var.alerts.dependency_failures.frequency, "PT15M")
  window_size         = try(var.alerts.dependency_failures.window_size, "PT15M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "microsoft.insights/components"
    metric_name      = "dependencies/failed"
    aggregation      = "Count"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.dependency_failures.threshold, 25)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# Application Insights Slow Requests Alert (Dynamic Threshold)
resource "azurerm_monitor_metric_alert" "slow_requests" {
  count               = var.enable_alerts && var.application_insights_enabled && try(var.alerts.slow_requests.enabled, false) ? 1 : 0
  name                = "${var.application_insights_name}-slow-requests"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_application_insights.app_insights[0].id]
  description         = "Performance issues"
  severity            = try(var.alerts.slow_requests.severity, 2)
  frequency           = try(var.alerts.slow_requests.frequency, "PT15M")
  window_size         = try(var.alerts.slow_requests.window_size, "PT15M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  dynamic_criteria {
    metric_namespace         = "microsoft.insights/components"
    metric_name              = "requests/duration"
    aggregation              = "Average"
    operator                 = "GreaterThan"
    alert_sensitivity        = try(var.alerts.slow_requests.alert_sensitivity, "Medium")
    evaluation_total_count   = try(var.alerts.slow_requests.evaluation_total_count, 4)
    evaluation_failure_count = try(var.alerts.slow_requests.evaluation_failure_count, 3)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# Application Insights Low Availability Alert
resource "azurerm_monitor_metric_alert" "low_availability" {
  count               = var.enable_alerts && var.application_insights_enabled && try(var.alerts.low_availability.enabled, false) ? 1 : 0
  name                = "${var.application_insights_name}-low-availability"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_application_insights.app_insights[0].id]
  description         = "Service health degraded"
  severity            = try(var.alerts.low_availability.severity, 0)
  frequency           = try(var.alerts.low_availability.frequency, "PT5M")
  window_size         = try(var.alerts.low_availability.window_size, "PT5M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "microsoft.insights/components"
    metric_name      = "availabilityResults/availabilityPercentage"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.low_availability.threshold, 99)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

