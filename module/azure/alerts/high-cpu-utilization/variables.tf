variable "monitoring_rg" {
  description = "Resource group for monitoring resources (alerts, action groups, log analytics)"
  type        = string
}

variable "monitoring_location" {
  description = "Location for monitoring resources"
  type        = string
}

variable "log_analytics_id" {
  description = "Resource ID of the Log Analytics Workspace"
  type        = string
}

variable "alert_name" {
  description = "Name of the scheduled query alert"
  type        = string
  default     = "high-cpu-alert"
}

variable "alert_description" {
  description = "Description of the scheduled query alert"
  type        = string
  default     = "CPU > 85% for 5 minutes"
}

variable "alert_severity" {
  description = "Severity of the alert (0=Critical, 4=Verbose)"
  type        = number
  default     = 2
}

variable "alert_threshold" {
  description = "Threshold for CPU usage percentage"
  type        = number
  default     = 85
}

variable "alert_frequency" {
  description = "Evaluation frequency for the alert (ISO8601 duration, e.g., PT5M)"
  type        = string
  default     = "PT5M"
}

variable "alert_window" {
  description = "Time window for evaluating the alert (ISO8601 duration, e.g., PT5M)"
  type        = string
  default     = "PT5M"
}

variable "action_group_ids" {
  description = "List of Action Group IDs to notify"
  type        = list(string)
}

variable "tags" {
  description = "Resource tags"
  type        = map(string)
  default     = {}
}