# Log Analytics Workspace Module Variables

variable "name" {
  description = "The name of the Log Analytics workspace"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the workspace will be created"
  type        = string
}



variable "action_group_id" {
  description = "Action Group ID for alerts"
  type        = string
  default     = ""
}

variable "enable_alerts" {
  description = "Enable monitoring alerts for Log Analytics workspace"
  type        = bool
  default     = true
}

variable "location" {
  description = "The Azure region where the workspace will be created"
  type        = string
}

variable "sku" {
  description = "The SKU of the Log Analytics workspace"
  type        = string
  default     = "PerGB2018"
  validation {
    condition     = contains(["Free", "PerNode", "PerGB2018", "Standard", "Premium"], var.sku)
    error_message = "SKU must be one of: Free, PerNode, PerGB2018, Standard, Premium."
  }
}

variable "retention_in_days" {
  description = "The workspace data retention in days (30-730 for PerGB2018, 30-2555 for others)"
  type        = number
  default     = 30
  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 2555
    error_message = "Retention must be between 30 and 2555 days."
  }
}

variable "daily_quota_gb" {
  description = "The workspace daily quota for ingestion in GB"
  type        = number
  default     = null
}

variable "internet_ingestion_enabled" {
  description = "Should the Log Analytics workspace allow ingestion from the internet"
  type        = bool
  default     = true
}

variable "internet_query_enabled" {
  description = "Should the Log Analytics workspace allow querying from the internet"
  type        = bool
  default     = true
}

variable "tags" {
  description = "A mapping of tags to assign to the workspace"
  type        = map(string)
  default     = {}
}

# Alert configuration variables (thresholds passed from root)

variable "alerts" {
  description = "Configuration for Log Analytics workspace alerts"
  type = object({
    data_cap = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    query_failures = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_duration = optional(string)
    }))
    high_ingestion_rate = optional(object({
      enabled   = bool
      sensitivity = string
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}

# Legacy variables for backward compatibility (deprecated, use alerts object instead)
variable "data_cap_threshold" {
  description = "[Deprecated] Threshold percentage for Log Analytics daily cap alert. Use alerts.data_cap.threshold instead."
  type        = number
  default     = 90
}

variable "query_availability_threshold" {
  description = "[Deprecated] Threshold percentage for query availability alert. Use alerts.query_failures.threshold instead."
  type        = number
  default     = 90
}

variable "high_ingestion_alert_sensitivity" {
  description = "[Deprecated] Alert sensitivity for high ingestion rate dynamic metric alert. Use alerts.high_ingestion_rate.sensitivity instead."
  type        = string
  default     = "Medium"
  validation {
    condition     = contains(["Low", "Medium", "High"], var.high_ingestion_alert_sensitivity)
    error_message = "high_ingestion_alert_sensitivity must be one of: Low, Medium, High."
  }
}

