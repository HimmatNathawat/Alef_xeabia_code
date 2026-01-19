# Azure WAF Policy Module Variables

variable "policy_name" {
  description = "Name of the WAF policy"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region where the WAF policy will be created"
  type        = string
}

variable "policy_enabled" {
  description = "Enable the WAF policy"
  type        = bool
  default     = true
}

variable "policy_mode" {
  description = "WAF policy mode (Detection or Prevention)"
  type        = string
  default     = "Prevention"
  validation {
    condition     = contains(["Detection", "Prevention"], var.policy_mode)
    error_message = "Policy mode must be either 'Detection' or 'Prevention'."
  }
}

variable "file_upload_limit_mb" {
  description = "File upload limit in MB"
  type        = number
  default     = 100
}

variable "file_upload_enforcement" {
  description = "Enable file upload enforcement"
  type        = bool
  default     = true
}

variable "max_request_body_size_in_kb" {
  description = "Maximum request body size in KB"
  type        = number
  default     = 128
}

variable "request_body_check" {
  description = "Enable request body check"
  type        = bool
  default     = true
}

variable "request_body_enforcement" {
  description = "Enable request body enforcement"
  type        = bool
  default     = true
}

variable "request_body_inspect_limit_in_kb" {
  description = "Request body inspect limit in KB"
  type        = number
  default     = 128
}

variable "js_challenge_cookie_expiration_in_minutes" {
  description = "JS challenge cookie expiration in minutes"
  type        = number
  default     = 30
}

variable "managed_rule_set_type" {
  description = "Type of managed rule set (OWASP or Microsoft_DefaultRuleSet)"
  type        = string
  default     = "OWASP"
  validation {
    condition     = contains(["OWASP", "Microsoft_DefaultRuleSet"], var.managed_rule_set_type)
    error_message = "Managed rule set type must be either 'OWASP' or 'Microsoft_DefaultRuleSet'."
  }
}

variable "managed_rule_set_version" {
  description = "Version of managed rule set"
  type        = string
  default     = "3.2"
}

variable "disabled_rule_groups" {
  description = "List of rule groups to disable"
  type = list(object({
    rule_group_name = string
    rules           = list(string)
  }))
  default = []
}

variable "managed_rule_exclusions" {
  description = "List of managed rule exclusions to exclude specific rules based on match variables. Defaults to empty array if not provided."
  type = list(object({
    match_variable          = string
    selector                = string
    selector_match_operator = string
    excluded_rule_set = optional(object({
      type    = optional(string)
      version = optional(string)
      rule_groups = optional(list(object({
        rule_group_name = string
        excluded_rules  = list(string)
      })), [])
    }))
  }))
  default = [] # Default empty array - prevents drift for WAF policies that don't need exclusions
}

variable "rule_group_overrides" {
  description = "List of rule group overrides to customize rule actions and enabled state within rule groups. Defaults to empty array if not provided."
  type = list(object({
    rule_group_name = string
    rules = list(object({
      id      = string
      action  = string
      enabled = bool
    }))
  }))
  default = []
}

variable "additional_managed_rule_sets" {
  description = "List of additional managed rule sets (e.g., Microsoft_BotManagerRuleSet). Defaults to empty array if not provided."
  type = list(object({
    type    = string
    version = string
  }))
  default = []
}

variable "custom_rules" {
  description = "List of custom WAF rules"
  type = list(object({
    name                 = string
    priority             = number
    rule_type            = string
    action               = string
    rate_limit_duration  = optional(string)
    rate_limit_threshold = optional(number)
    group_rate_limit_by  = optional(string)
    match_conditions = list(object({
      match_variables = list(object({
        variable_name = string
        selector      = optional(string, null)
      }))
      operator           = string
      negation_condition = bool
      match_values       = list(string)
      transforms         = optional(list(string), [])
    }))
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}
