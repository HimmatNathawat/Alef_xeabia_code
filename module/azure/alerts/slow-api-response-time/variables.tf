variable "alert_name" {
  type        = string
  description = "The name of the API Slow Response alert"
}

variable "resource_group_name" {
  type        = string
  description = "The resource group for the alert"
}

variable "location" {
  type        = string
  description = "The Azure location of the alert"
}

variable "description" {
  type        = string
  description = "Description of the alert"
}

variable "severity" {
  type        = number
  description = "Severity of the alert (0=Sev0, 1=Sev1, ...)"
}

variable "enabled" {
  type        = bool
  description = "Enable or disable the alert"
}

variable "evaluation_frequency" {
  type        = string
  description = "Evaluation frequency (ISO 8601 duration)"
}

variable "window_duration" {
  type        = string
  description = "Time window for evaluation (ISO 8601 duration)"
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Log Analytics workspace ID for querying"
}

variable "time_bin" {
  type        = string
  description = "Time bin for summarizing metrics (e.g., '5m')"
}

variable "threshold_ms" {
  type        = number
  description = "Threshold in milliseconds for slow API responses"
}

variable "time_aggregation_method" {
  type        = string
  description = "Time aggregation method (e.g., 'Average')"
}

variable "operator" {
  type        = string
  description = "Comparison operator (e.g., 'GreaterThan')"
}

variable "action_group_id" {
  type        = string
  description = "Action Group ID to notify"
}

variable "tags" {
  type        = map(string)
  description = "Tags for the alert resource"
}
