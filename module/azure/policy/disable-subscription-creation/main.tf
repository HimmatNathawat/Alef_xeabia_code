# Custom Policy Definition to Disable Subscription Creation
resource "azurerm_policy_definition" "deny_subscription_creation" {
  name         = var.policy_name
  policy_type  = "Custom"
  mode         = "All"
  display_name = var.policy_display_name
  description  = var.policy_description

  management_group_id = var.management_group_id

  metadata = jsonencode({
    version  = "1.0.0"
    category = "Subscription Management"
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        {
          field  = "type"
          equals = "Microsoft.Subscription/aliases"
        }
      ]
    }
    then = {
      effect = "[parameters('effect')]"
    }
  })

  parameters = jsonencode({
    effect = {
      type = "String"
      metadata = {
        displayName = "Effect"
        description = "Enable or disable the execution of the policy"
      }
      allowedValues = [
        "Deny",
        "Audit",
        "Disabled"
      ]
      defaultValue = "Deny"
    }
  })

  lifecycle {
    prevent_destroy = true
  }
}

# Policy Assignment at Management Group
resource "azurerm_management_group_policy_assignment" "deny_subscription_creation" {
  name                 = var.assignment_name
  display_name         = var.assignment_display_name
  description          = "Assignment of policy to prevent subscription creation at root tenant level"
  management_group_id  = var.management_group_id
  policy_definition_id = azurerm_policy_definition.deny_subscription_creation.id
  enforce              = var.enforcement_mode == "Default" ? true : false

  metadata = jsonencode({
    assignedBy = "Terraform"
    version    = "1.0.0"
  })

  parameters = jsonencode({
    effect = {
      value = "Deny"
    }
  })

  # Optional: Identity for remediation tasks (if needed in future)
  # identity {
  #   type = "SystemAssigned"
  # }

  # Optional: Non-compliance messages
  non_compliance_message {
    content = "Subscription creation at the root management group is not permitted. Please contact your Azure administrator for assistance."
  }

  lifecycle {
    prevent_destroy = true
  }
}

