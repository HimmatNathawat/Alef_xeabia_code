# Azure Route Table Association Module
# This module associates a route table with a subnet

# Route Table Association
resource "azurerm_subnet_route_table_association" "association" {
  count = var.create_association ? 1 : 0

  subnet_id      = var.subnet_id
  route_table_id = var.route_table_id
  lifecycle {
    prevent_destroy = false
  }
}
