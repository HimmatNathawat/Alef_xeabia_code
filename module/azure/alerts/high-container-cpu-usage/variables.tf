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
}

variable "alert_description" {
  description = "Description for the scheduled query alert"
  type        = string
}

variable "alert_severity" {
  description = "Severity of the alert (0=Critical, 4=Verbose)"
  type        = number
}

variable "alert_frequency" {
  description = "Frequency (ISO8601) at which the query is run (e.g., PT5M)"
  type        = string
}

variable "alert_window" {
  description = "Lookback window (ISO8601) for the query (e.g., PT15M)"
  type        = string
}

variable "action_group_id" {
  description = "Action Group ID(s) to send the alert"
  type        = list(string)
}

variable "tags" {
  description = "Tags to apply to the alert"
  type        = map(string)
  default     = {}
}
