# Variables for SQL Database Advanced Threat Protection Policy Module

variable "management_group_id" {
  description = "ID of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "sql-adv-threat-protect"
}

variable "assignment_display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "SQL Database should have Advanced Threat Protection enabled"
}

variable "assignment_description" {
  description = "Description of the policy assignment"
  type        = string
  default     = "Automatically configures SQL databases to have Advanced Threat Protection enabled for security monitoring"
}

variable "location" {
  description = "Location for the managed identity used by the policy assignment"
  type        = string
  default     = "East US"
}


