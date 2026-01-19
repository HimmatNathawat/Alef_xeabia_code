variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/1e66c121-a66a-4b1f-9b83-0fd99bf0fc2d"
}

variable "management_group_id" {
  description = "Display name of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits whether Key Vaults have soft delete enabled for data protection"
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = true
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "keyvault-softdelete"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Key vaults should have soft delete enabled"
}


