variable "exemption_name" {
  description = "Name of the policy exemption"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group where the exemption will be applied"
  type        = string
}

variable "policy_assignment_name" {
  description = "Name of the policy assignment to exempt from"
  type        = string
}

variable "policy_assignment_management_group_id" {
  description = "Management group ID where the policy assignment exists"
  type        = string
}

variable "exemption_category" {
  description = "Category of the exemption (Waiver or Mitigated)"
  type        = string
  default     = "Waiver"
  validation {
    condition     = contains(["Waiver", "Mitigated"], var.exemption_category)
    error_message = "Exemption category must be either 'Waiver' or 'Mitigated'."
  }
}

variable "display_name" {
  description = "Display name for the exemption"
  type        = string
}

variable "description" {
  description = "Description of why the exemption is needed"
  type        = string
}

variable "expiry_date" {
  description = "Optional expiry date for the exemption (ISO 8601 format)"
  type        = string
  default     = null
}

