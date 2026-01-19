
variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/c39ba22d-4428-4149-b981-70acb31fc383"
}

variable "management_group_id" {
  description = "Management group ID where the policy will be assigned"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits Azure Key Vault Managed HSM for purge protection enablement"
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = true
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "hsm-purge"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Audit: Managed HSM purge protection enabled"
}

