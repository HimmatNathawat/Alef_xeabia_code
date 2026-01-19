variable "alert_name" {
  description = "Name of the App Service HTTP 5xx alert"
  type        = string
  default = "app-service-http-5xx"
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
  default     = "Alert when App Service has HTTP 5xx errors"
}

variable "enabled" {
  description = "Whether the alert is enabled"
  type        = bool
  default     = true
}

variable "severity" {
  description = "Alert severity (0-4)"
  type        = number
  default     = 1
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

variable "threshold" {
  description = "Number of 5xx errors to trigger alert"
  type        = number
  default     = 10
}

variable "time_bin" {
  description = "Time bin for aggregation"
  type        = string
  default     = "5m"
}

variable "time_aggregation_method" {
  description = "Time aggregation method"
  type        = string
  default     = "Total"
}

variable "operator" {
  description = "Comparison operator"
  type        = string
  default     = "GreaterThan"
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

variable "kql_window_duration" {
  description = "The time window duration used in KQL queries for alert evaluation (e.g., 5m, 10m, 15m)."
  type        = string
  default     = "5m"
}

variable "http_status_column" {
  description = "Column in AppServiceHTTPLogs that contains HTTP status code"
  type        = string
  default     = "scStatus"  # Replace with your actual column name if different
}