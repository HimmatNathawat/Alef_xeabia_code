variable "policy_assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "azure-backup-vms"
}

variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/013e242c-8828-4970-87b3-ab247555486d"
}

variable "management_group_id" {
  description = "Display name of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Audit: Azure Backup enabled for VMs"
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits whether Azure Backup is enabled on virtual machines in this management group."
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = false
}