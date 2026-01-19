# Assign the MFA-for-delete policy at MG scope
resource "azurerm_management_group_policy_assignment" "mfa_delete" {
  name                = var.assignment_name
  management_group_id = var.management_group_id
  # Built-in policy definition ID (preview)
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/db4a9d17-db75-4f46-9fcb-9f9526604417"

  display_name = var.display_name
  description  = var.description
  # Allowed values: AuditAction, DenyAction, Disabled
  parameters = jsonencode({
    effect = {
      value = "AuditAction" # change to "AuditAction" if you only want audit
    }
  })

  # No identity/location needed since this is not a Deploy* effect

  lifecycle {
    prevent_destroy = true
  }
}
