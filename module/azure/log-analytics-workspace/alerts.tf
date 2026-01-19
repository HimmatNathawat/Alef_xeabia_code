# Alert 1: Log Analytics Data Cap - Daily Cap > 90% reached
resource "azurerm_monitor_metric_alert" "data_cap" {
  name                = "${var.name}-data-cap-alert"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_log_analytics_workspace.this.id]
  description         = "Ingestion limit approaching - Daily cap > 90% reached"
  severity            = try(var.alerts.data_cap.severity, 2)
  frequency           = try(var.alerts.data_cap.frequency, "PT1H")
  window_size         = try(var.alerts.data_cap.window_size, "PT1H")
  auto_mitigate       = false
  enabled             = true
  tags                = var.tags

  dynamic_criteria {
    metric_namespace         = "Microsoft.OperationalInsights/workspaces"
    metric_name              = "Average_% Used Memory"
    aggregation              = "Average"
    operator                 = "GreaterOrLessThan"
    alert_sensitivity        = "Medium"
    evaluation_total_count   = 4
    evaluation_failure_count = 4
    skip_metric_validation   = false
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# Alert 2: Log Analytics Query Failures - Failed Queries > 10%
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "query_failures" {
  name                 = "${var.name}-query-availability-alert"
  resource_group_name  = var.resource_group_name
  location             = data.azurerm_resource_group.rg.location
  description          = "Query availability is low - Availability < 90%"
  severity             = try(var.alerts.query_failures.severity, 2)
  enabled              = true
  evaluation_frequency = try(var.alerts.query_failures.frequency, "PT30M")
  window_duration      = try(var.alerts.query_failures.window_duration, "PT30M")
  scopes               = [azurerm_log_analytics_workspace.this.id]
  tags                 = var.tags

  criteria {
    query                   = <<-QUERY
      AzureMetrics
      | where ResourceProvider == "MICROSOFT.OPERATIONALINSIGHTS"
      | where MetricName == "AvailabilityRate_Query"
      | summarize AverageAvailability = avg(Average)
    QUERY
    time_aggregation_method = "Average"
    threshold               = try(var.alerts.query_failures.threshold, var.query_availability_threshold)
    operator                = "LessThan"
    metric_measure_column   = "AverageAvailability"

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [var.action_group_id]
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# Alert 3: High Log Ingestion Rate - Anomaly detection
resource "azurerm_monitor_metric_alert" "high_ingestion_rate" {
  name                = "${var.name}-high-ingestion-rate-alert"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_log_analytics_workspace.this.id]
  description         = "Unusual log volume detected"
  severity            = try(var.alerts.high_ingestion_rate.severity, 2)
  frequency           = try(var.alerts.high_ingestion_rate.frequency, "PT1H")
  window_size         = try(var.alerts.high_ingestion_rate.window_size, "PT1H")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  dynamic_criteria {
    metric_namespace         = "Microsoft.OperationalInsights/workspaces"
    metric_name              = "Ingestion Volume"
    aggregation              = "Count"
    operator                 = "GreaterThan"
    alert_sensitivity        = try(var.alerts.high_ingestion_rate.sensitivity, var.high_ingestion_alert_sensitivity)
    evaluation_total_count   = 4
    evaluation_failure_count = 3
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# Alert 4: HTTP 5xx Errors - Error Percentage > 50%
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "http_5xx_errors" {
  name                 = "${var.name}-http-5xx-errors-alert"
  resource_group_name  = var.resource_group_name
  location             = data.azurerm_resource_group.rg.location
  description          = "HTTP 5xx server errors detected - Error percentage > 50% for ibda-perf-pool backend pool"
  severity             = 1
  enabled              = true
  evaluation_frequency = "PT5M"
  window_duration      = "PT5M"
  scopes               = [azurerm_log_analytics_workspace.this.id]
  tags                 = var.tags

  criteria {
    query                   = <<-QUERY
      AzureDiagnostics
      | where ResourceType == "APPLICATIONGATEWAYS"
      | where Category == "ApplicationGatewayAccessLog"
      | where backendPoolName_s contains "ibda-perf-pool"
      | where TimeGenerated >= ago(5m)
      | summarize
          TotalRequests = count(),
          ServerErrors = countif(toint(httpStatus_d) between (500 .. 599))
      | extend ErrorPercentage = (ServerErrors * 100.0) / TotalRequests
      | where ErrorPercentage > 50
    QUERY
    time_aggregation_method = "Count"
    threshold               = 0
    operator                = "GreaterThan"

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [var.action_group_id]
  }
}

# Alert 5: HTTP 4xx Errors - Error Percentage > 50%
resource "azurerm_monitor_scheduled_query_rules_alert_v2" "http_4xx_errors" {
  name                 = "${var.name}-http-4xx-errors-alert"
  resource_group_name  = var.resource_group_name
  location             = data.azurerm_resource_group.rg.location
  description          = "HTTP 4xx client errors detected - Error percentage > 50% for ibda-perf-pool backend pool"
  severity             = 2
  enabled              = true
  evaluation_frequency = "PT5M"
  window_duration      = "PT5M"
  scopes               = [azurerm_log_analytics_workspace.this.id]
  tags                 = var.tags

  criteria {
    query                   = <<-QUERY
      AzureDiagnostics
      | where ResourceType == "APPLICATIONGATEWAYS"
      | where Category == "ApplicationGatewayAccessLog"
      | where backendPoolName_s contains "ibda-perf-pool"
      | where TimeGenerated >= ago(5m)
      | summarize
          TotalRequests = count(),
          ClientErrors = countif(toint(httpStatus_d) between (400 .. 499))
      | extend ErrorPercentage = (ClientErrors * 100.0) / TotalRequests
      | where ErrorPercentage > 50
    QUERY
    time_aggregation_method = "Count"
    threshold               = 0
    operator                = "GreaterThan"

    failing_periods {
      minimum_failing_periods_to_trigger_alert = 1
      number_of_evaluation_periods             = 1
    }
  }

  action {
    action_groups = [var.action_group_id]
  }
}

# Data source for resource group location
data "azurerm_resource_group" "rg" {
  name = var.resource_group_name
}

