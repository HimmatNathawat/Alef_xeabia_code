resource "azurerm_management_group_policy_assignment" "activity_log_policy_assignment" {
  name                 = var.policy_assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/b02aacc0-b073-424e-8298-42b22829ee0a"

  display_name = var.display_name
  description  = var.description
  enforce      = var.enforce
   lifecycle {
    prevent_destroy = true
  }
}
