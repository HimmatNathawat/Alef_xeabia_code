# Storage Account Module Variables

variable "storage_account_name" {
  description = "Name of the storage account"
  type        = string
}
variable "storage_account_id_sa" {
  description = "ID of the storage account"
  type        = string
  default     = null
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "enable_static_website" {
  type    = bool
  default = false
}

variable "location" {
  description = "Azure region for the storage account"
  type        = string
}

variable "account_tier" {
  description = "Tier of the storage account"
  type        = string
}

variable "account_replication_type" {
  description = "Type of replication for the storage account"
  type        = string
  default     = ""
}

variable "account_kind" {
  description = "Kind of the storage account"
  type        = string
  default     = ""
}

variable "public_network_access_enabled" {
  description = "Whether public network access is enabled"
  type        = bool
  default     = false
}

# variable "allowed_ip_rules" {
#   description = "List of IP addresses or CIDR blocks allowed to access the storage account"
#   type        = list(string)
#   default     = []
# }

# variable "allowed_subnet_ids" {
#   description = "List of subnet IDs allowed to access the storage account"
#   type        = list(string)
#   default     = []
# }

variable "allow_nested_items_to_be_public" {
  description = "Whether to allow nested items to be public"
  type        = bool
  default     = false
}

variable "min_tls_version" {
  description = "Minimum TLS version for the storage account"
  type        = string
  default     = "TLS1_2"
  validation {
    condition     = contains(["TLS1_0", "TLS1_1", "TLS1_2"], var.min_tls_version)
    error_message = "Minimum TLS version must be 'TLS1_0', 'TLS1_1', or 'TLS1_2'."
  }
}

variable "shared_access_key_enabled" {
  description = "Whether to enable shared access key authentication"
  type        = bool
  default     = false
}


variable "sftp_enabled" {
  description = "Whether SFTP is enabled"
  type        = bool
  default     = false
}

# CORS configuration variables
variable "cors_allowed_headers" {
  description = "CORS allowed headers"
  type        = list(string)
  default     = []
}

variable "cors_allowed_methods" {
  description = "CORS allowed methods"
  type        = list(string)
  default     = []
}

variable "cors_allowed_origins" {
  description = "CORS allowed origins"
  type        = list(string)
  default     = []
}

variable "cors_exposed_headers" {
  description = "CORS exposed headers"
  type        = list(string)
  default     = []
}

variable "cors_max_age_in_seconds" {
  description = "CORS max age in seconds"
  type        = number
  default     = 0
}

variable "versioning_enabled" {
  description = "Whether versioning is enabled for blobs"
  type        = bool
  default     = false
}

variable "change_feed_enabled" {
  description = "Whether change feed is enabled"
  type        = bool
  default     = false
}

variable "change_feed_retention_days" {
  description = "Number of days to retain change feed"
  type        = number
  default     = 0
}

variable "delete_retention_days" {
  description = "Number of days to retain deleted blobs"
  type        = number
  default     = 0
}

variable "container_delete_retention_days" {
  description = "Number of days to retain deleted containers"
  type        = number
  default     = 0
}

variable "container_access_type" {
  description = "Access type for containers"
  type        = string
  default     = "private"
  validation {
    condition     = contains(["private", "blob", "container"], var.container_access_type)
    error_message = "Container access type must be 'private', 'blob', or 'container'."
  }
}

variable "container_names" {
  description = "List of container names to create"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to the storage account"
  type        = map(string)
  default     = {}
}

# Private Endpoint Variables
variable "create_private_endpoint" {
  description = "Whether to create private endpoint for the storage account"
  type        = bool
  default     = false
}

variable "private_endpoints" {
  description = "Map of private endpoints configuration"
  type = map(object({
    endpoint_name     = string
    connection_name   = string
    subresource_name  = string
    dns_zone_group = optional(object({
      group_name   = string
      dns_zone_id  = string
    }), null)
  }))
  default = {}
}

variable "subnet_id" {
  description = "ID of the subnet for private endpoint"
  type        = string
  default     = ""
}


# Diagnostic Settings
variable "enable_diagnostic_settings" {
  type        = bool
  description = "Whether to enable diagnostic settings for the storage account"
  default     = true
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "The ID of the Log Analytics workspace for diagnostic settings"
  default     = null
}

variable "diagnostic_setting_name" {
  type        = string
  description = "Name for the diagnostic setting"
  default     = null
}

# Alert Configuration
variable "enable_alerts" {
  description = "Enable monitoring alerts for Storage Account"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for Storage Account alerts"
  type = object({
    unavailable = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    capacity_critical = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    capacity_warning = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    latency_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    transaction_volume = optional(object({
      enabled   = bool
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
      alert_sensitivity = optional(string)
      evaluation_total_count = optional(number)
      evaluation_failure_count = optional(number)
    }))
  })
  default = {}
}