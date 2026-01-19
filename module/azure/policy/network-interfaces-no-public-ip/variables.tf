variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/83a86a26-fd1f-447c-b59d-e51f44264114"
}

variable "management_group_id" {
  description = "Management group ID where the policy will be assigned"
  type        = string
  default     = ""
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Denies creation of network interfaces with public IP addresses for security"
}

variable "location" {
  description = "Locations for the policy assignment"
  type        = list(string)
  default     = ["UAE North"]
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = true
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "nics-no-public-ip"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Deny: Network interfaces should not have public IP addresses"
}

