variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/d8cf8476-a2ec-4916-896e-992351803c44"
}

variable "management_group_id" {
  description = "Display name of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits key rotation policy compliance for keys in Key Vault"
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = true
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "key-rotation"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Keys should have a rotation policy ensuring that their rotation is scheduled within the specified number of days after creation"
}


