variable "alert_name" {
  description = "Name of the alert"
  type        = string
}

variable "resource_group_name" {
  description = "Resource Group name where the alert will be created"
  type        = string
}

variable "location" {
  description = "Azure region of the alert"
  type        = string
}

variable "description" {
  description = "Description of the alert"
  type        = string
}

variable "severity" {
  description = "Severity level of the alert"
  type        = number
}

variable "enabled" {
  description = "Whether the alert is enabled"
  type        = bool
}

variable "frequency_minutes" {
  description = "Evaluation frequency in minutes"
  type        = number
}

variable "time_window_minutes" {
  description = "Time window in minutes for the query"
  type        = number
}

variable "threshold" {
  description = "Threshold for triggering the alert"
  type        = number
}

variable "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace to query"
  type        = string
}

variable "action_group_id" {
  description = "ID of the action group to trigger when alert fires"
  type        = string
}

variable "tags" {
  description = "Tags to assign to the alert"
  type        = map(string)
  default     = {}
}
