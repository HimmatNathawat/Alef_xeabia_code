# SQL Database IE Policy Module
# This module assigns the built-in Azure Policy for SQL Database Transparent Data Encryption

# Management Group Policy Assignment using built-in policy definition
resource "azurerm_management_group_policy_assignment" "sql_database_ie" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/3a58212a-c829-4f13-9872-6371df2fd0b4"
  display_name         = var.assignment_display_name
  description          = var.assignment_description
  
  # Configure the built-in policy parameters
  parameters = jsonencode({
    "effect" = {
      "value" = "Deny"
    }
  })

  lifecycle {
    prevent_destroy = true
  }
}
