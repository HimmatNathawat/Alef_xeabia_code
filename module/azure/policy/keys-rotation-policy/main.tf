resource "azurerm_management_group_policy_assignment" "key_rotation_policy_audit" {
  name                 = var.assignment_name
  display_name         = var.display_name
  description          = var.description
  management_group_id  = var.management_group_id

  # Built-in policy definition ID for Key rotation
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/d8cf8476-a2ec-4916-896e-992351803c44"

  enforce = var.enforce

  parameters = jsonencode({
    effect = {
      value = "Audit"
    }
    maximumDaysToRotate = {
      value = 90  # rotation threshold in days
    }
  })
}
