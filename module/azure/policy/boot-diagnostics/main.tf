resource "azurerm_policy_definition" "bootdiag_audit" {
  name         = var.policy_definition_name
  policy_type  = var.policy_type
  mode         = var.mode
  display_name = var.policy_display_name
  description  = var.description

  management_group_id = var.management_group_id

  policy_rule = <<POLICY_RULE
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

  lifecycle {
    prevent_destroy = true
  }
}
resource "azurerm_management_group_policy_assignment" "bootdiag_audit_assignment" {
  name                 = var.assignment_name
  policy_definition_id = azurerm_policy_definition.bootdiag_audit.id
  management_group_id  = var.management_group_id

  display_name = var.assignment_display_name
  description  = var.assignment_description
  enforce      = var.enforce
  location     = var.location[0]

  lifecycle {
    prevent_destroy = true
  }
}
