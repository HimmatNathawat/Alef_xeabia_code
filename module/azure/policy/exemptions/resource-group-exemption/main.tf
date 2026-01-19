# Generic Resource Group-Level Policy Exemption Module
# This module creates a policy exemption at the resource group level

# Data source for resource group
data "azurerm_resource_group" "target" {
  name = var.resource_group_name
}

# Construct policy assignment ID
# Format: /providers/Microsoft.Management/managementGroups/{mgName}/providers/Microsoft.Authorization/policyAssignments/{assignmentName}
locals {
  policy_assignment_id = "${var.policy_assignment_management_group_id}/providers/Microsoft.Authorization/policyAssignments/${var.policy_assignment_name}"
}

# Resource Group Policy Exemption
resource "azurerm_resource_group_policy_exemption" "exemption" {
  name                 = var.exemption_name
  resource_group_id    = data.azurerm_resource_group.target.id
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

