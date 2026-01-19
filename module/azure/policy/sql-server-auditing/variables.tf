# Variables for SQL Server Auditing Policy Module

variable "management_group_id" {
  description = "ID of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "sql-audit"
}

variable "assignment_display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "SQL servers should have auditing enabled"
}

variable "assignment_description" {
  description = "Description of the policy assignment"
  type        = string
  default     = "Automatically configures SQL servers to have auditing enabled for security compliance"
}

variable "storage_accounts_resource_group" {
  description = "Resource group name for storage accounts used by SQL server auditing"
  type        = string
  default     = ""
}

variable "location" {
  description = "Location for the managed identity used by the policy assignment"
  type        = string
  default     = "East US"
}


