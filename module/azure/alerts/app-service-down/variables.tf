variable "alert_name" {
  type        = string
  description = "Name of the alert"
}

variable "resource_group_name" {
  type        = string
  description = "Resource group for the alert"
}

variable "location" {
  type        = string
  description = "Azure region for the alert"
}

variable "description" {
  type        = string
  description = "Description of the alert"
}

variable "severity" {
  type        = number
  description = "Severity of the alert"
}

variable "enabled" {
  type        = bool
  default     = true
}

variable "evaluation_frequency" {
  type        = string
  description = "Evaluation frequency e.g., PT5M"
}

variable "window_duration" {
  type        = string
  description = "Window duration e.g., PT10M"
}

variable "time_bin" {
  type        = string
  description = "Time bin for summarize in KQL e.g., 5m"
}

variable "threshold" {
  type        = number
  description = "Threshold to trigger alert"
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Log Analytics workspace ID"
}

variable "action_group_id" {
  type        = string
  description = "Action group ID to trigger"
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "kql_window_duration" {
  description = "KQL-friendly duration for App Service down alert (e.g., 10m, 5m, 1h)"
  type        = string
  default     = "10m"
}
