

variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/a06d0189-92e8-4dba-b0c4-08d7669fce7d"
}

variable "management_group_id" {
  description = "Management group ID where the policy will be assigned"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Configures storage accounts to disable public network access for improved security"
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = true
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "storage-disable"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Modify: Disable public network access to Storage Accounts"
}

variable "location" {
  description = "Locations for the policy assignment"
  type        = list(string)
  default     = ["Central India"]
}

