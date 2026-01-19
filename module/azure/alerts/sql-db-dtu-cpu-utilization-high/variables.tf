variable "alert_name" {
  description = "The name of the SQL High DTU alert"
  type        = string
}

variable "resource_group_name" {
  description = "The resource group in which the alert will be created"
  type        = string
}

variable "location" {
  description = "Azure location where the alert resource will reside"
  type        = string
}

variable "description" {
  description = "Description of the alert purpose"
  type        = string
}

variable "severity" {
  description = "Severity of the alert (0=Sev0/P1, 1=Sev1/P2, etc.)"
  type        = number
}

variable "enabled" {
  description = "Flag to enable or disable the alert"
  type        = bool
}

variable "log_analytics_workspace_id" {
  description = "The ID of the Log Analytics workspace to query for metrics"
  type        = string
}

variable "evaluation_frequency" {
  description = "How often the alert rule runs to evaluate data (ISO 8601 duration, e.g., PT5M)"
  type        = string
}

variable "window_duration" {
  description = "Time window over which to evaluate the metric (ISO 8601 duration, e.g., PT10M)"
  type        = string
}

variable "time_bin" {
  description = "Time bin size for summarizing metrics (e.g., 5m, 10m)"
  type        = string
}

variable "threshold" {
  description = "The threshold value that triggers the alert"
  type        = number
}

variable "operator" {
  description = "Comparison operator to apply for the threshold (GreaterThan, LessThan, etc.)"
  type        = string
}

variable "action_group_id" {
  description = "The ID of the Azure Monitor Action Group to notify when the alert fires"
  type        = string
}

variable "tags" {
  description = "A map of tags to apply to the alert resource"
  type        = map(string)
  default     = {}
}
