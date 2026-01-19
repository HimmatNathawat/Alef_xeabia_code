# Variables for Allowed Locations Policy Module

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "allowed-locations"
}

variable "management_group_id" {
  description = "ID of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Allowed locations"
}

variable "description" {
  description = "Description of the policy assignment"
  type        = string
  default     = "This policy enables you to restrict the locations your organization can specify when deploying resources"
}

variable "allowed_locations" {
  description = "List of allowed locations for resources"
  type        = list(string)
  default     = ["UAE North", "Central India"]
}
