variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/db4a9d17-db75-4f46-9fcb-9f9526604417"
}

variable "management_group_id" {
  description = "Display name of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits whether users must authenticate with multi-factor authentication to delete resources"
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "mfa-required-to-delete"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "[Preview] Require MFA to delete resources"
}


