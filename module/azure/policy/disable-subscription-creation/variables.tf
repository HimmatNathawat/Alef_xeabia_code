variable "policy_name" {
  description = "Name of the policy definition"
  type        = string
  default     = "DisableSubscriptionCreation"
}

variable "management_group_id" {
  description = "Management group ID where the policy will be created and assigned"
  type        = string
  default     = ""
}

variable "policy_display_name" {
  description = "Display name for the policy definition"
  type        = string
  default     = "Disable Subscription Creation"
}

variable "policy_description" {
  description = "Description for the policy definition"
  type        = string
  default     = "Denies the creation of new subscriptions at the Root Tenant Group level for governance control"
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "disable-sub-creation"
}

variable "assignment_display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Deny: Disable Subscription Creation"
}

variable "enforcement_mode" {
  description = "Enforcement mode for the policy assignment (Default or DoNotEnforce)"
  type        = string
  default     = "Default"
  validation {
    condition     = contains(["Default", "DoNotEnforce"], var.enforcement_mode)
    error_message = "Enforcement mode must be either 'Default' or 'DoNotEnforce'."
  }
}

