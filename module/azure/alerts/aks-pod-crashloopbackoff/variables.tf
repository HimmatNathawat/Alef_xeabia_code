variable "alert_name" {
  description = "Name of the AKS pod crashloop alert"
  type        = string
  default = "aks-pod-crashloopbackoff"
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
  default     = "Alert when AKS pod enters CrashLoopBackOff state"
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
  default     = "PT10M"
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID"
  type        = string
}

variable "restart_threshold" {
  description = "Number of restarts to trigger alert"
  type        = number
  default     = 3
}

variable "time_bin" {
  description = "Time bin for aggregation"
  type        = string
  default     = "10m"
}

variable "time_aggregation_method" {
  description = "Time aggregation method"
  type        = string
  default     = "Count"
}

variable "operator" {
  description = "Comparison operator"
  type        = string
  default     = "GreaterThan"
}

variable "minimum_failing_periods" {
  description = "Minimum failing periods to trigger alert"
  type        = number
  default     = 1
}

variable "number_of_evaluation_periods" {
  description = "Number of evaluation periods"
  type        = number
  default     = 1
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