resource "azurerm_management_group_policy_assignment" "keyvault_softdelete_audit" {
  name                 = var.assignment_name
  display_name         = var.display_name
  description          = var.description
  management_group_id  = var.management_group_id

  # Built-in Policy Definition for "Key vaults should have soft delete enabled"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/1e66c121-a66a-4b1f-9b83-0fd99bf0fc2d"
  enforce = var.enforce

  parameters = jsonencode({
    effect = {
      value = "Audit"
    }
  })
  lifecycle {
    prevent_destroy = true
  }
}
