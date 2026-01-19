# VNet Peering Module
terraform {
  required_providers {
    azurerm = {
      source = "hashicorp/azurerm"
    }
  }
}

# Creates bidirectional VNet peering between Hub and Spoke subscriptions

# Single resource block to create multiple VNet peerings
resource "azurerm_virtual_network_peering" "peerings" {
  for_each                  = var.peerings
  name                      = each.value.peering_name
  resource_group_name       = each.value.resource_group_name
  virtual_network_name      = each.value.virtual_network_name
  remote_virtual_network_id = each.value.remote_virtual_network_id

  allow_virtual_network_access = each.value.allow_virtual_network_access
  allow_forwarded_traffic      = each.value.allow_forwarded_traffic

  lifecycle {
    prevent_destroy = true
  }
}
