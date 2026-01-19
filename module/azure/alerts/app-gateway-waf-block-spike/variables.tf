variable "alert_name" {
  description = "Name of the WAF block spike alert"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group for the alert"
  type        = string
}

variable "location" {
  description = "Azure region for the alert"
  type        = string
}

variable "description" {
  description = "Description of the alert"
  type        = string
}

variable "enabled" {
  description = "Whether the alert is enabled"
  type        = bool
  default     = true
}

variable "severity" {
  description = "Alert severity (0=Sev0, 4=Sev4)"
  type        = number
}

variable "frequency_minutes" {
  description = "How often the alert query runs (minutes)"
  type        = number
}

variable "time_window_minutes" {
  description = "Time window for the query (minutes)"
  type        = number
}

variable "threshold" {
  description = "Number of blocked requests threshold to trigger alert"
  type        = number
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID"
  type        = string
}

variable "action_group_id" {
  description = "Action group ID for notifications"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the alert"
  type        = map(string)
  default     = {}
}
