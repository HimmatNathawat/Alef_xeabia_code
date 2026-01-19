resource "azurerm_management_group_policy_assignment" "nics_disable_ip_forwarding_deny" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/88c0b9da-ce96-4b03-9635-f29a937e2900"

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