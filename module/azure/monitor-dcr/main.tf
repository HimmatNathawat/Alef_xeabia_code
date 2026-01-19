terraform {
  required_version = ">= 1.5.0"
}

resource "azurerm_monitor_data_collection_rule" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  destinations {
    log_analytics {
      name                  = var.destination_name
      workspace_resource_id = var.workspace_resource_id
    }
  }

  dynamic "data_flow" {
    for_each = toset(var.streams)
    content {
      streams       = [data_flow.key]
      destinations  = [var.destination_name]
      output_stream = data_flow.key
      transform_kql = "source"
    }
  }

  data_sources {
    performance_counter {
      name                           = var.perf_counter_name
      streams                        = ["Microsoft-Perf"]
      sampling_frequency_in_seconds  = var.perf_sampling_frequency_in_seconds
      counter_specifiers             = var.perf_counter_specifiers
    }

    dynamic "windows_event_log" {
      for_each = var.include_windows_event ? [1] : []
      content {
        name          = "win-events-basic"
        streams       = ["Microsoft-WindowsEvent"]
        x_path_queries = [
          "Application!*[System[(Level=1 or Level=2 or Level=3)]][@Name='Application']",
          "System!*[System[(Level=1 or Level=2 or Level=3)]][@Name='System']"
        ]
      }
    }

    dynamic "syslog" {
      for_each = var.include_syslog ? [1] : []
      content {
        name           = var.syslog_name
        streams        = ["Microsoft-Syslog"]
        facility_names = var.syslog_facility_names
        log_levels     = var.syslog_log_levels
      }
    }
  }
}

resource "azurerm_monitor_data_collection_rule_association" "this" {
  count                   = var.create_association ? 1 : 0
  name                    = var.association_name
  target_resource_id      = var.target_resource_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.this.id
}

