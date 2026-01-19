## Reusable Subnet Module
resource "azurerm_subnet" "subnet" {
  name                 = var.subnet_name
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.virtual_network_name
  address_prefixes     = var.address_prefixes

  # Optional: Service endpoints
  service_endpoints = var.service_endpoints

  # Optional: Delegations
  dynamic "delegation" {
    for_each = var.delegations != null ? var.delegations : []
    content {
      name = delegation.value.name

      dynamic "service_delegation" {
        for_each = delegation.value.service_delegation != null ? [delegation.value.service_delegation] : []
        content {
          name    = service_delegation.value.name
          actions = service_delegation.value.actions
        }
      }
    }
  }

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      service_endpoints,
      delegation,
    ]
  }
}
