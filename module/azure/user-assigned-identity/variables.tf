# User Assigned Managed Identity Module Variables

variable "name" {
  description = "The name of the User Assigned Managed Identity"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the identity will be created"
  type        = string
}

variable "location" {
  description = "The Azure region where the identity will be created"
  type        = string
}

variable "tags" {
  description = "A mapping of tags to assign to the identity"
  type        = map(string)
  default     = {}
}

