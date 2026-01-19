resource "azurerm_management_group_policy_assignment" "email_notify_high_alerts" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/0b15565f-aa9e-48ba-8619-45960f2c314d"

  display_name = var.display_name
  description  = var.description
  enforce      = var.enforce

  parameters = var.parameters
  lifecycle {
    prevent_destroy = true
  }
}
