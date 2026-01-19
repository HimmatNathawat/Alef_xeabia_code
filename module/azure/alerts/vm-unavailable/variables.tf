variable "alert_name" {
  description = "The name of the VM Heartbeat alert"
  type        = string
}

variable "resource_group_name" {
  description = "The resource group where the alert will be created"
  type        = string
}

variable "location" {
  description = "Azure location of the alert"
  type        = string
}

variable "description" {
  description = "Description of the alert"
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
  description = "ID of the Log Analytics workspace to query Heartbeat data"
  type        = string
}

variable "evaluation_frequency" {
  description = "How often the alert rule evaluates (ISO 8601 duration, e.g., PT5M)"
  type        = string
}

variable "window_duration" {
  description = "Time window over which to evaluate the metric (ISO 8601 duration, e.g., PT10M)"
  type        = string
}

variable "heartbeat_threshold_minutes" {
  description = "Number of minutes without heartbeat to trigger the alert"
  type        = number
}

variable "action_group_id" {
  description = "The ID of the Azure Monitor Action Group to notify"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the alert"
  type        = map(string)
  default     = {}
}
