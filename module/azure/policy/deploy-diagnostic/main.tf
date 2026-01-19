# Custom Policy Definition
resource "azurerm_policy_definition" "deploy_network_watcher" {
  name                 = var.policy_definition_name
  policy_type          = var.policy_type
  mode                 = var.mode
  management_group_id  = var.management_group_id
  display_name         = var.policy_display_name
  description          = var.description

  
  
  # Policy rule for DeployIfNotExists
  policy_rule = <<EOF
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
  
  # Optional: Parameters definition if your policy accepts parameters
  # parameters = file("${path.module}/policies/deny-nics-ip-params.json")
  
  metadata = var.metadata

  lifecycle {
    prevent_destroy = true
  }
}

# Policy Assignment at Management Group level
resource "azurerm_management_group_policy_assignment" "deploy_network_watcher_assignment" {
  name                 = var.assignment_name
  policy_definition_id = azurerm_policy_definition.deploy_network_watcher.id
  management_group_id  = var.management_group_id
  
  display_name = var.assignment_display_name
  description  = var.assignment_description
  enforce      = var.enforce
  location     = var.location[0]  # Required for managed identity
  
  # Managed identity is REQUIRED for DeployIfNotExists policies
  identity {
    type = var.identity_type
  }

  lifecycle {
    prevent_destroy = true
  }
}