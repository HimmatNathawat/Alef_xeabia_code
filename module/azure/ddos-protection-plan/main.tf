# Azure DDoS Protection Plan Module
# This module creates a reusable DDoS protection plan

resource "azurerm_network_ddos_protection_plan" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}
