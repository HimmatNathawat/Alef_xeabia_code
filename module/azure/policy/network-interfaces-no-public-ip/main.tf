resource "azurerm_management_group_policy_assignment" "nics_no_public_ip_deny" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/83a86a26-fd1f-447c-b59d-e51f44264114"

  display_name = var.display_name
  description  = var.description
  enforce      = var.enforce
  location     = var.location[0]

  identity {
    type = "SystemAssigned"
  }

  lifecycle {
    prevent_destroy = true
  }

}

