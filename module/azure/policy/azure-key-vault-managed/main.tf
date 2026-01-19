resource "azurerm_management_group_policy_assignment" "hsm_purge_protection_audit" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/c39ba22d-4428-4149-b981-70acb31fc383"

  display_name = var.display_name
  description  = var.description
  enforce      = var.enforce

  parameters = jsonencode({
    effect = {
      value = "Audit"
    }
  })
}
