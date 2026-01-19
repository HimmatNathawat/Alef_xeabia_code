resource "azurerm_monitor_workspace" "this" {
  count               = var.create_new_workspace ? 1 : 0
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes = [tags["Created"]]
  }
}

data "azurerm_monitor_workspace" "existing" {
  count               = var.create_new_workspace ? 0 : 1
  name                = var.existing_workspace_name
  resource_group_name = var.resource_group_name
}

locals {
  workspace_id   = var.create_new_workspace ? azurerm_monitor_workspace.this[0].id : data.azurerm_monitor_workspace.existing[0].id
  workspace_name = var.create_new_workspace ? azurerm_monitor_workspace.this[0].name : data.azurerm_monitor_workspace.existing[0].name
}

resource "azurerm_monitor_data_collection_endpoint" "dce" {
  for_each            = var.data_collection_endpoints
  name                = each.value.name
  resource_group_name = var.resource_group_name
  location            = var.location
  kind                = coalesce(try(each.value.kind, null), "Linux")
  description         = try(each.value.description, null)
  tags                = merge(var.tags, try(each.value.tags, {}), {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes = [tags["Created"]]
  }
}

resource "azurerm_monitor_data_collection_rule" "dcr" {
  for_each                    = var.data_collection_rules
  name                        = each.value.name
  resource_group_name         = var.resource_group_name
  location                    = coalesce(try(each.value.location, null), var.location)
  data_collection_endpoint_id = azurerm_monitor_data_collection_endpoint.dce[each.value.data_collection_endpoint_key].id
  description                 = try(each.value.description, null)
  tags                        = merge(var.tags, try(each.value.tags, {}), {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  dynamic "destinations" {
    for_each = [1]
    content {
      dynamic "monitor_account" {
        for_each = try(each.value.destinations.use_monitor_account, true) ? [1] : []
        content {
          monitor_account_id = local.workspace_id
          name               = "MonitorAccount"
        }
      }

      dynamic "log_analytics" {
        for_each = try(each.value.destinations.log_analytics, [])
        content {
          workspace_resource_id = log_analytics.value.workspace_resource_id
          name                  = log_analytics.value.name
        }
      }

      dynamic "event_hub" {
        for_each = try(each.value.destinations.event_hub, [])
        content {
          event_hub_id = event_hub.value.event_hub_id
          name         = event_hub.value.name
        }
      }

      dynamic "storage_blob" {
        for_each = try(each.value.destinations.storage_blob, [])
        content {
          storage_account_id = storage_blob.value.storage_account_id
          container_name     = storage_blob.value.container_name
          name               = storage_blob.value.name
        }
      }

      dynamic "azure_monitor_metrics" {
        for_each = try(each.value.destinations.azure_monitor_metrics, [])
        content {
          name = azure_monitor_metrics.value.name
        }
      }
    }
  }

  dynamic "data_flow" {
    for_each = each.value.data_flows
    content {
      streams       = data_flow.value.streams
      destinations  = data_flow.value.destinations
      output_stream = try(data_flow.value.output_stream, null)
    }
  }

  dynamic "data_sources" {
    for_each = [1]
    content {
      dynamic "prometheus_forwarder" {
        for_each = try(each.value.prometheus_forwarders, [])
        content {
          name    = prometheus_forwarder.value.name
          streams = prometheus_forwarder.value.streams
        }
      }

      dynamic "syslog" {
        for_each = try(each.value.syslog, [])
        content {
          name           = syslog.value.name
          streams        = syslog.value.streams
          facility_names = syslog.value.facility_names
          log_levels     = syslog.value.log_levels
        }
      }

      dynamic "windows_event_log" {
        for_each = try(each.value.windows_event_logs, [])
        content {
          name           = windows_event_log.value.name
          streams        = windows_event_log.value.streams
          x_path_queries = windows_event_log.value.x_path_queries
        }
      }

      dynamic "performance_counter" {
        for_each = try(each.value.performance_counters, [])
        content {
          name                          = performance_counter.value.name
          streams                       = performance_counter.value.streams
          counter_specifiers            = performance_counter.value.counter_specifiers
          sampling_frequency_in_seconds = performance_counter.value.sampling_frequency_in_seconds
        }
      }
    }
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes = [tags["Created"]]
  }
}

resource "azurerm_dashboard_grafana" "this" {
  count               = var.enable_managed_grafana ? 1 : 0
  name                = var.grafana_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.grafana_sku
  api_key_enabled     = var.grafana_api_key_enabled
  grafana_major_version = var.grafana_major_version
  public_network_access_enabled = var.grafana_public_network_access_enabled

  azure_monitor_workspace_integrations {
    resource_id = local.workspace_id
  }

  identity {
    type = "SystemAssigned"
  }

  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
  lifecycle {
    prevent_destroy = true
    ignore_changes = [tags["Created"]]
  }
}

resource "azurerm_role_assignment" "grafana_monitor_workspace_reader" {
  count               = var.enable_managed_grafana ? 1 : 0
  scope               = local.workspace_id
  role_definition_name = "Monitoring Data Reader"
  principal_id        = azurerm_dashboard_grafana.this[0].identity[0].principal_id
  skip_service_principal_aad_check = true
}
