# SQL Database Advanced Threat Protection Policy Module
# This module assigns the built-in Azure Policy for SQL Database Advanced Threat Protection

# Management Group Policy Assignment using built-in policy definition
resource "azurerm_management_group_policy_assignment" "sql_database_advance_threat_protect" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/80ed5239-4122-41ed-b54a-6f1fa7552816"
  display_name         = var.assignment_display_name
  description          = var.assignment_description
  
  # Configure the built-in policy parameters
  parameters = jsonencode({
    "effect" = {
      "value" = "DeployIfNotExists"
    }
  })

  # Required for DeployIfNotExists policies - managed identity for remediation
  identity {
    type = "SystemAssigned"
  }

  # Required location for the managed identity
  location = var.location

  lifecycle {
    prevent_destroy = true
  }
}
