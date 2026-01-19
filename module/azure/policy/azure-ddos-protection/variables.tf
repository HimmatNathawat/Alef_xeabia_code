
variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/a7aca53f-2ed4-4466-a25e-0b45ade68efd"
}

variable "management_group_id" {
  description = "Management group ID where the policy will be assigned"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits whether Azure DDoS Protection is enabled for virtual networks"
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = true
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "ddos-protection-audit"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Audit: Azure DDoS Protection should be enabled"
}
