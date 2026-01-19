# Allowed Locations Policy Module
# This module creates a policy assignment for allowed locations using the built-in Azure policy

# Built-in Policy Definition (using data source)
data "azurerm_policy_definition" "allowed_locations" {
  display_name = "Allowed locations"
}

# Management Group Policy Assignment
resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = data.azurerm_policy_definition.allowed_locations.id
  display_name         = var.display_name
  description          = var.description
  
  parameters = jsonencode({
    "listOfAllowedLocations" = {
      "value" = var.allowed_locations
    }
  })

  lifecycle {
    prevent_destroy = true
  }
}
