variable "management_group_id" {
  description = "Display name of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "email-notify-high"
}

variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/0b15565f-aa9e-48ba-8619-45960f2c314d"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Audit: Email notification for high severity alerts"
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = false
}

variable "parameters" {
  description = "Parameters for the policy assignment in JSON format"
  type        = string
  default     = <<EOF
{
  "effect": {
    "value": "AuditIfNotExists"
  }
}
EOF
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits whether email notification for high severity alerts is enabled for subscription owners"
}


