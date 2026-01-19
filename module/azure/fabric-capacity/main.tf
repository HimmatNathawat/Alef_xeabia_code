resource "azurerm_resource_group_template_deployment" "fabric_capacity" {
  name                = var.deployment_name
  resource_group_name = var.resource_group_name
  deployment_mode     = var.deployment_mode

  # Tags with automatic Created timestamp
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [
      tags["Created"],
      template_content  # Prevent changes to template_content to avoid unnecessary updates from timestamp()
    ]
  }

  template_content = jsonencode({
    "$schema"        = var.template_schema
    "contentVersion" = var.content_version
    "resources" = [
      {
        "type"       = var.resource_type
        "apiVersion" = var.api_version
        "name"       = var.fabric_capacity_name
        "location"   = var.location
        "tags"       = merge(var.tags, {
          Created = formatdate("YYYY-MM-DD", timestamp())
        })
        "sku" = {
          "name" = var.sku_name
          "tier" = var.sku_tier
        }
        "properties" = {
          "administration" = {
            "members" = var.admin_emails
          }
        }
      }
    ]
  })
}