# Generic Subscription-Level Policy Exemption Module
# This module creates a policy exemption at the subscription level

# Data source for subscription
data "azurerm_subscription" "target" {
  subscription_id = var.subscription_id
}

# Construct policy assignment ID
# Format: /providers/Microsoft.Management/managementGroups/{mgName}/providers/Microsoft.Authorization/policyAssignments/{assignmentName}
locals {
  policy_assignment_id = "${var.policy_assignment_management_group_id}/providers/Microsoft.Authorization/policyAssignments/${var.policy_assignment_name}"
}

# Subscription Policy Exemption
resource "azurerm_subscription_policy_exemption" "exemption" {
  name                 = var.exemption_name
  subscription_id      = data.azurerm_subscription.target.id
  policy_assignment_id = local.policy_assignment_id
  exemption_category   = var.exemption_category
  display_name         = var.display_name
  description          = var.description
  
  # Optional: Expiry date for temporary exemptions
  expires_on = var.expiry_date

  lifecycle {
    prevent_destroy = true
  }
}

