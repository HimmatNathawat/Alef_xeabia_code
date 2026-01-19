variable "name" {
  description = "The name for the Azure Monitor workspace"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "location" {
  description = "The Azure region where resources should be created"
  type        = string
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "enable_managed_grafana" {
  description = "Whether to create an Azure Managed Grafana instance bound to this workspace"
  type        = bool
  default     = false
}

variable "grafana_name" {
  description = "Name of the Managed Grafana instance (when enabled)"
  type        = string
  default     = "mg-monitor"
}

variable "grafana_sku" {
  description = "SKU for Managed Grafana"
  type        = string
  default     = "Standard"
}

variable "grafana_public_network_access_enabled" {
  description = "Enable public network access for Grafana"
  type        = bool
  default     = true
}

variable "grafana_api_key_enabled" {
  description = "Enable API keys for Grafana"
  type        = bool
  default     = false
}

variable "grafana_major_version" {
  description = "Major version of Grafana"
  type        = string
  default     = "11"
}

variable "create_new_workspace" {
  description = "Whether to create a new Azure Monitor workspace or use an existing one"
  type        = bool
  default     = true
}

variable "existing_workspace_name" {
  description = "Name of an existing Azure Monitor workspace to use (if create_new_workspace is false)"
  type        = string
  default     = ""
}

variable "data_collection_endpoints" {
  description = "Map of Data Collection Endpoints to create"
  type = map(object({
    name        = string
    kind        = optional(string, "Linux")
    description = optional(string, null)
    tags        = optional(map(string), {})
  }))
  default = {}
}

variable "data_collection_rules" {
  description = "Map of Data Collection Rules to create. Supports Prometheus via prometheus_forwarders."
  type = map(object({
    name                         = string
    location                     = optional(string)
    data_collection_endpoint_key = string
    description                  = optional(string, null)
    tags                         = optional(map(string), {})

    destinations = object({
      use_monitor_account = optional(bool, true)
      log_analytics       = optional(list(object({
        name                  = string
        workspace_resource_id = string
      })), [])
      event_hub           = optional(list(object({
        name         = string
        event_hub_id = string
      })), [])
      storage_blob        = optional(list(object({
        name               = string
        storage_account_id = string
        container_name     = string
      })), [])
      azure_monitor_metrics = optional(list(object({
        name = string
      })), [])
    })

    data_flows = list(object({
      streams       = list(string)
      destinations  = list(string)
      output_stream = optional(string)
    }))

    prometheus_forwarders = optional(list(object({
      name    = string
      streams = list(string)
    })), [])

    # Additional data sources
    syslog = optional(list(object({
      name            = string
      streams         = list(string)
      facility_names  = list(string)
      log_levels      = list(string)
    })), [])

    windows_event_logs = optional(list(object({
      name            = string
      streams         = list(string)
      x_path_queries  = list(string)
    })), [])

    performance_counters = optional(list(object({
      name                           = string
      streams                        = list(string)
      counter_specifiers             = list(string)
      sampling_frequency_in_seconds  = number
    })), [])
  }))
  default = {}
}
