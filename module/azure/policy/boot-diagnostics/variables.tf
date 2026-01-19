variable "management_group_id" {
  description = "Display name of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "policy_definition_name" {
  description = "Name of the policy definition"
  type        = string
  default     = "bootdiag-audit-policy"
}

variable "policy_type" {
  description = "Type of the policy definition"
  type        = string
  default     = "Custom"
}

variable "mode" {
  description = "Mode of the policy definition"
  type        = string
  default     = "Indexed"
}

variable "policy_display_name" {
  description = "Display name for the policy definition"
  type        = string
  default     = "Audit VMs without Boot Diagnostics"
}

variable "policy_rule" {
  description = "Policy rule in JSON format"
  type        = string
  default     = <<POLICY_RULE
  {
    "if": {
      "allOf": [
        {
          "field": "type",
          "equals": "Microsoft.Compute/virtualMachines"
        },
        {
          "anyOf": [
            {
              "field": "Microsoft.Compute/virtualMachines/diagnosticsProfile.bootDiagnostics.enabled",
              "exists": "false"
            },
            {
              "field": "Microsoft.Compute/virtualMachines/diagnosticsProfile.bootDiagnostics.enabled",
              "equals": "false"
            }
          ]
        }
      ]
    },
    "then": {
      "effect": "audit"
    }
  }
  POLICY_RULE
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "bootdiag-audit"
}

variable "assignment_display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Audit Boot Diagnostics should be enabled on all VMs"
}

variable "assignment_description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits whether boot diagnostics are enabled on virtual machines in this management group"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Boot Diagnostics should be enabled on virtual machines"
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Audits whether boot diagnostics are enabled on virtual machines in this management group"
}

variable "enforce" {
  description = "Whether to enforce the policy or just audit"
  type        = bool
  default     = true
}

variable "location" {
  description = "Locations for the policy assignment"
  type        = list(string)
  default     = ["UAE North"]
}
