variable "alert_name" {
  description = "Name of the disk latency alert"
  type        = string
  default = "high-disk-i-o-latency"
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
  default     = "Alert when disk latency is high"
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

variable "threshold_ms" {
  description = "Disk latency threshold in milliseconds"
  type        = number
  default     = 20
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

variable "number_of_evaluation_periods" {
  description = "Number of evaluation periods"
  type        = number
  default     = 1
}

variable "minimum_failing_periods" {
  description = "Minimum failing periods to trigger alert"
  type        = number
  default     = 1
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