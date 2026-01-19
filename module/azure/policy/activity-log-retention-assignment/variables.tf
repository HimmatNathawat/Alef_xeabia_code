variable "policy_assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "activity-log-retention"
}

variable "policy_definition_id" {
  description = "ID of the policy definition"
  type        = string
  default     = "/providers/Microsoft.Authorization/policyDefinitions/b02aacc0-b073-424e-8298-42b22829ee0a"
}

variable "management_group_id" {
  description = "Management group ID where the policy will be assigned"
  type        = string
  default     = ""
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Activity log should be retained for at least one year"
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Ensures Activity logs are retained for at least 365 days."
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = true
}
