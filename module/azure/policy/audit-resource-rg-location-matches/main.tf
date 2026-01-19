resource "azurerm_management_group_policy_assignment" "audit_resource_location_matches_rg_location" {
  name                 = var.policy_assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/0a914e76-4921-4c19-b460-a2d36003525a"
  location             = var.location[0]
  display_name         = var.display_name
  description          = var.description
  enforce              = var.enforce
   lifecycle {
    prevent_destroy = true
  }
}