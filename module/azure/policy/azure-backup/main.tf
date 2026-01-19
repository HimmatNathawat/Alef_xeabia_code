resource "azurerm_management_group_policy_assignment" "vm_backup_audit" {
  name                 = var.policy_assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/013e242c-8828-4970-87b3-ab247555486d"

  display_name = var.display_name
  description  = var.description
  enforce      = var.enforce

  identity {
    type = "SystemAssigned"
  }

  # Parameters needed for AuditIfNotExists
  parameters = jsonencode({
    effect = {
      value = "AuditIfNotExists"
    }
  })

   lifecycle {
    prevent_destroy = false
  }
}
