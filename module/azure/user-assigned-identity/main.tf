# User Assigned Managed Identity Module
# This module creates a User Assigned Managed Identity with proper tagging and lifecycle management

resource "azurerm_user_assigned_identity" "this" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
  
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}
