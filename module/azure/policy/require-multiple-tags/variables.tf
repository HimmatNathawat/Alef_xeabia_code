# Variables for Require Multiple Tags Policy Module

variable "policy_definition_name" {
  description = "Name of the custom policy definition"
  type        = string
  default     = "require-multiple-tags"
}

variable "management_group_id" {
  description = "ID of the management group where the policy will be defined and assigned"
  type        = string
  default     = ""
}

variable "policy_display_name" {
  description = "Display name for the policy definition"
  type        = string
  default     = "Require Multiple Specific Tags"
}

variable "policy_description" {
  description = "Description of the policy definition"
  type        = string
  default     = "Enforces that all resources have the required tags: Purpose, Owner, Build, Environment, Data, CrownJewel, BIA, and Created"
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "require-multiple-tags"
}

variable "assignment_display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Require Multiple Specific Tags"
}

variable "assignment_description" {
  description = "Description of the policy assignment"
  type        = string
  default     = "Enforces all required tags on all resources"
}

# Tag name variables
variable "purpose_tag_name" {
  description = "Name of the Purpose tag"
  type        = string
  default     = "Purpose"
}

variable "owner_tag_name" {
  description = "Name of the Owner tag"
  type        = string
  default     = "Owner"
}

variable "build_tag_name" {
  description = "Name of the Build tag"
  type        = string
  default     = "Build"
}

variable "environment_tag_name" {
  description = "Name of the Environment tag"
  type        = string
  default     = "Environment"
}

variable "data_tag_name" {
  description = "Name of the Data tag"
  type        = string
  default     = "Data"
}

variable "crown_jewel_tag_name" {
  description = "Name of the CrownJewel tag"
  type        = string
  default     = "CrownJewel"
}

variable "bia_tag_name" {
  description = "Name of the BIA tag"
  type        = string
  default     = "BIA"
}

variable "created_tag_name" {
  description = "Name of the Created tag"
  type        = string
  default     = "Created"
}

variable "not_scopes" {
  description = "List of scopes to exclude from policy assignment"
  type        = list(string)
  default     = []
}

variable "excluded_resource_types" {
  description = "List of resource types to exclude from policy enforcement (e.g., virtualNetworkPeerings)"
  type        = list(string)
  default     = []
}