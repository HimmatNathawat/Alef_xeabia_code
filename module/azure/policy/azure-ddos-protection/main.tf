resource "azurerm_management_group_policy_assignment" "ddos_protection_audit" {
  name                 = var.assignment_name
  display_name         = var.display_name
  description          = var.description
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/a7aca53f-2ed4-4466-a25e-0b45ade68efd"

  enforce = var.enforce
}
#check for only public ip