# SQL Server Auditing Policy Module
# This module assigns the built-in Azure Policy for SQL Server auditing

# Management Group Policy Assignment using built-in policy definition
resource "azurerm_management_group_policy_assignment" "sql_server_auditing" {
  name                 = var.assignment_name
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/f4c68484-132f-41f9-9b6d-3e4b1cb55036"
  display_name         = var.assignment_display_name
  description          = var.assignment_description
  
  # Configure the built-in policy to use DeployIfNotExists effect and required parameters
  parameters = jsonencode({
    "effect" = {
      "value" = "DeployIfNotExists"
    },
    "storageAccountsResourceGroup" = {
      "value" = var.storage_accounts_resource_group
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
