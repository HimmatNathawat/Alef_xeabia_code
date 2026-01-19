variable "alert_name" {
  description = "Name of the DNS failure alert"
  type        = string
  default = "dns-query-failure-rate"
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
  default     = "Alert when DNS failure rate is high"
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

variable "frequency_minutes" {
  description = "How often to check (in minutes)"
  type        = number
  default     = 5
}

variable "time_window_minutes" {
  description = "Time window to evaluate (in minutes)"
  type        = number
  default     = 5
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID"
  type        = string
}

variable "failure_rate_threshold" {
  description = "DNS failure rate percentage threshold"
  type        = number
  default     = 5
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