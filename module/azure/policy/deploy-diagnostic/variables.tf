variable "management_group_id" {
  description = "Display name of the management group where the policy will be assigned"
  type        = string
  default     = ""
}

variable "policy_definition_name" {
  description = "Name of the policy definition"
  type        = string
  default     = "deploy-network"
}

variable "policy_type" {
  description = "Type of the policy definition"
  type        = string
  default     = "Custom"
}

variable "mode" {
  description = "Mode of the policy definition"
  type        = string
  default     = "All"
}

variable "policy_display_name" {
  description = "Display name for the policy definition"
  type        = string
  default     = "Deploy Network Watcher if not exists"
}

variable "policy_rule" {
  description = "Policy rule in JSON format"
  type        = string
  default     = <<EOF
{
  "if": {
    "allOf": [
      {
        "field": "type",
        "equals": "Microsoft.Resources/subscriptions"
      }
    ]
  },
  "then": {
    "effect": "deployIfNotExists",
    "details": {
      "type": "Microsoft.Network/networkWatchers",
      "existenceCondition": {
        "field": "location",
        "equals": "[field('location')]"
      },
      "roleDefinitionIds": [
        "/providers/Microsoft.Authorization/roleDefinitions/4d97b98b-1d4f-4787-a291-c67834d212e7"
      ],
      "deployment": {
        "properties": {
          "mode": "incremental",
          "template": {
            "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
            "contentVersion": "1.0.0.0",
            "parameters": {
              "networkWatcherName": {
                "type": "string"
              },
              "location": {
                "type": "string"
              }
            },
            "resources": [
              {
                "type": "Microsoft.Network/networkWatchers",
                "apiVersion": "2020-05-01",
                "name": "[parameters('networkWatcherName')]",
                "location": "[parameters('location')]",
                "properties": {}
              }
            ]
          },
          "parameters": {
            "networkWatcherName": {
              "value": "[concat('NetworkWatcher_', field('location'))]"
            },
            "location": {
              "value": "[field('location')]"
            }
          }
        }
      }
    }
  }
}
EOF
}

variable "metadata" {
  description = "Metadata for the policy definition"
  type        = string
  default     = <<EOF
{
  "category": "Network",
  "version": "1.0.0"
}
EOF
}

variable "assignment_name" {
  description = "Name of the policy assignment"
  type        = string
  default     = "deploy-network"
}

variable "assignment_display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Deploy Network Watcher - Assignment"
}

variable "assignment_description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Assignment of policy to deploy Network Watcher where it doesn't exist"
}

variable "identity_type" {
  description = "Type of managed identity for the policy assignment"
  type        = string
  default     = "SystemAssigned"
}

variable "display_name" {
  description = "Display name for the policy assignment"
  type        = string
  default     = "Deploy Network Watcher if not exists"
}

variable "description" {
  description = "Description for the policy assignment"
  type        = string
  default     = "Deploys Network Watcher in subscriptions where it does not exist"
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
