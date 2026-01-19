locals {
  normalized_subscription_id = startswith(var.subscription_id, "/subscriptions/") ? var.subscription_id : "/subscriptions/${var.subscription_id}"
  normalized_start_date      = can(regex("^\\d{4}-\\d{2}-\\d{2}T", var.start_date)) ? var.start_date : "${var.start_date}T00:00:00Z"
}

resource "azurerm_consumption_budget_subscription" "budget" {
  name            = var.budget_name
  subscription_id = local.normalized_subscription_id

  amount     = var.budget_amount
  time_grain = var.time_grain

  time_period {
    start_date = local.normalized_start_date
    end_date   = var.end_date
  }

  dynamic "notification" {
    for_each = var.notifications
    content {
      enabled        = notification.value.enabled
      threshold      = notification.value.threshold
      operator       = notification.value.operator
      threshold_type = lookup(notification.value, "threshold_type", "Actual")

      contact_emails = var.contact_emails
      contact_roles  = lookup(notification.value, "contact_roles", [])
      contact_groups = lookup(notification.value, "contact_groups", [])
    }
  }

  dynamic "filter" {
    for_each = length(var.filter_dimensions) > 0 || length(var.filter_tags) > 0 ? [1] : []
    content {
      dynamic "dimension" {
        for_each = var.filter_dimensions
        content {
          name     = dimension.value.name
          operator = dimension.value.operator
          values   = dimension.value.values
        }
      }

      dynamic "tag" {
        for_each = var.filter_tags
        content {
          name     = tag.value.name
          operator = tag.value.operator
          values   = tag.value.values
        }
      }
    }
  }
}

# Cost Management View required for anomaly alerts
resource "azapi_resource" "cost_view" {
  count = var.enable_anomaly_alerts ? 1 : 0

  type      = "Microsoft.CostManagement/views@2023-03-01"
  name      = "cost-view-${replace(var.budget_name, "budget-alert-", "")}"
  parent_id = local.normalized_subscription_id

  body = {
    properties = {
      displayName = "Cost View for Anomaly Detection"
      chart      = "Line"
      accumulated = "false"
      kpis = [
        {
          type    = "Forecast"
          enabled = true
        },
        {
          type    = "Budget"
          enabled = true
        }
      ]
      pivots = [
        {
          type = "Dimension"
          name = "ServiceName"
        },
        {
          type = "Dimension"
          name = "MeterCategory"
        },
        {
          type = "Dimension"
          name = "ResourceGroupName"
        }
      ]
      query = {
        type    = "ActualCost"
        timeframe = "MonthToDate"
        dataSet = {
          granularity = "Daily"
          aggregation = {
            totalCost = {
              name     = "PreTaxCost"
              function = "Sum"
            }
          }
        }
      }
    }
  }
}

# Optional: Cost Anomaly Scheduled Action (created per subscription)
resource "azapi_resource" "cost_anomaly_alert" {
  count = var.enable_anomaly_alerts ? 1 : 0

  type      = "Microsoft.CostManagement/scheduledActions@2023-03-01"
  name      = "anomaly-alert"
  parent_id = local.normalized_subscription_id
  schema_validation_enabled = false

  body = {
    properties = {
      displayName = "Cost Anomaly Alert"
      status      = "Enabled"
      kind        = "Anomaly"
      viewId      = azapi_resource.cost_view[0].id
      schedule = {
        frequency = "Daily"
        startDate = local.normalized_start_date
        endDate   = timeadd(local.normalized_start_date, "8760h")
      }
      notification = {
        subject = "Cost anomaly detected"
        to      = var.contact_emails
      }
      scope = local.normalized_subscription_id
    }
  }

  depends_on = [azapi_resource.cost_view]
}