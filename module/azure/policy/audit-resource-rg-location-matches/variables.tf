variable "policy_assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "audit-rg-location"
}

variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/0a914e76-4921-4c19-b460-a2d36003525a"
}

variable "management_group_id" {
  description = "Display name of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "location" {
  description = "Locations for the policy assignment"
  type        = list(string)
  default     = ["UAE North"]
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Audit: Resource location matches resource group location"
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits resources to ensure their location matches that of the resource group."
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = false
}

variable "parameters" {
  description = "Parameters for the policy assignment (JSON string)"
  type        = string
  default     = null
}

variable "enable_managed_identity" {
  description = "Whether to create a managed identity for the policy assignment"
  type        = bool
  default     = false
}

