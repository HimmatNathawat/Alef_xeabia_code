# Private Endpoint Module
# Creates Azure Private Endpoint for storage accounts

# Single resource block to create multiple private endpoints
resource "azurerm_private_endpoint" "endpoints" {
  for_each            = var.endpoints
  name                = each.value.endpoint_name
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = each.value.connection_name
    private_connection_resource_id = var.target_resource_id
    subresource_names              = [each.value.subresource_name]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = each.value.dns_zone_group != null ? [each.value.dns_zone_group] : []
    content {
      name                 = private_dns_zone_group.value.group_name
      private_dns_zone_ids = [private_dns_zone_group.value.dns_zone_id]
    }
  }

  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = false
    ignore_changes  = [tags["Created"]]
  }
}
