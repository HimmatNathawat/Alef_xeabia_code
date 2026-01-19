# Variables for SQL Database IE Policy Module

variable "management_group_id" {
  description = "ID of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "sql-ie"
}

variable "assignment_display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "SQL Database should have Transparent Data Encryption enabled"
}

variable "assignment_description" {
  description = "Description of the policy assignment"
  type        = string
  default     = "Denies SQL databases that don't have Transparent Data Encryption enabled for data protection"
}


