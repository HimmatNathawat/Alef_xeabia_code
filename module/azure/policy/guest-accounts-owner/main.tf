resource "azurerm_management_group_policy_assignment" "guest_accounts_owner_removed" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/339353f6-2387-4a45-abe4-7f529d121046"

  display_name = var.display_name
  description  = var.description
  enforce      = var.enforce

 lifecycle {
    prevent_destroy = true
  }
  parameters = jsonencode({
    effect = {
      value = "AuditIfNotExists"
    }
  })
}
