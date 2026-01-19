variable "budget_name" {
  description = "Name of the budget alert"
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "budget_amount" {
  description = "Budget amount in USD"
  type        = number
}

variable "time_grain" {
  description = "Time grain for the budget (Monthly, Quarterly, Annually)"
  type        = string
  default     = "Monthly"

  validation {
    condition     = contains(["Monthly", "Quarterly", "Annually"], var.time_grain)
    error_message = "time_grain must be Monthly, Quarterly, or Annually"
  }
}

variable "start_date" {
  description = "Start date for the budget in YYYY-MM-DD format"
  type        = string
}

variable "end_date" {
  description = "End date for the budget in YYYY-MM-DD format (optional)"
  type        = string
  default     = null
}

variable "contact_emails" {
  description = "List of email addresses to receive notifications"
  type        = list(string)
}

variable "enable_anomaly_alerts" {
  description = "Enable creation of Cost Management anomaly alert"
  type        = bool
  default     = true
}

variable "notifications" {
  description = "List of notification configurations"
  type = list(object({
    enabled        = bool
    threshold      = number
    operator       = string
    threshold_type = optional(string)
    contact_roles  = optional(list(string))
    contact_groups = optional(list(string))
  }))
  default = [
    {
      enabled        = true
      threshold      = 85
      operator       = "GreaterThan"
      threshold_type = "Actual"
    },
    {
      enabled        = true
      threshold      = 110
      operator       = "GreaterThan"
      threshold_type = "Forecasted"
    }
  ]
}

variable "filter_dimensions" {
  description = "Filter dimensions for the budget"
  type = list(object({
    name     = string
    operator = string
    values   = list(string)
  }))
  default = []
}

variable "filter_tags" {
  description = "Filter tags for the budget"
  type = list(object({
    name     = string
    operator = string
    values   = list(string)
  }))
  default = []
}
