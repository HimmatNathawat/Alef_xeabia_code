variable "alert_name" {
  description = "Name of the blob capacity alert"
  type        = string
  default = "blob-storage-capacity-threshold"
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Azure location"
  type        = string
}

variable "description" {
  description = "Alert description"
  type        = string
  default     = "Alert when blob storage capacity usage is high"
}

variable "enabled" {
  description = "Whether the alert is enabled"
  type        = bool
  default     = true
}

variable "severity" {
  description = "Alert severity (0-4)"
  type        = number
  default     = 2
}

variable "evaluation_frequency" {
  description = "How often to evaluate"
  type        = string
  default     = "PT5M"
}

variable "window_duration" {
  description = "Time window to evaluate"
  type        = string
  default     = "PT5M"
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID"
  type        = string
}

variable "capacity_threshold_percent" {
  description = "Storage capacity threshold percentage"
  type        = number
  default     = 80
}

variable "total_capacity_bytes" {
  description = "Total storage capacity in bytes"
  type        = number
  default     = 1099511627776  # 1TB
}

variable "time_bin" {
  description = "Time bin for aggregation"
  type        = string
  default     = "5m"
}

variable "time_aggregation_method" {
  description = "Time aggregation method"
  type        = string
  default     = "Average"
}

variable "operator" {
  description = "Comparison operator"
  type        = string
  default     = "GreaterThan"
}

variable "action_group_id" {
  description = "Action group resource ID"
  type        = string
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}