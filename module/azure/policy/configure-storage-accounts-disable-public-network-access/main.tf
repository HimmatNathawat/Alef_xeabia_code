resource "azurerm_management_group_policy_assignment" "storage_disable_public_access_modify" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/a06d0189-92e8-4dba-b0c4-08d7669fce7d"

  display_name = var.display_name
  description  = var.description
  enforce      = var.enforce
  location = var.location[0]


  identity {
    type = "SystemAssigned"
  }
}