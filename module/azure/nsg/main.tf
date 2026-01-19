# Network Security Group
resource "azurerm_network_security_group" "nsg" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  # Tags with automatic Created timestamp
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    create_before_destroy = true
    ignore_changes = [tags]
  }
}

# Security Rules
resource "azurerm_network_security_rule" "rules" {
  for_each = { for idx, rule in var.security_rules : rule.name => rule }

  name                        = each.value.name
  priority                    = each.value.priority
  direction                   = each.value.direction
  access                      = each.value.access
  protocol                    = each.value.protocol
  source_port_range           = each.value.source_port_range
  destination_port_range      = each.value.destination_port_range
  source_address_prefix       = each.value.source_address_prefix
  destination_address_prefix  = each.value.destination_address_prefix
  network_security_group_name = azurerm_network_security_group.nsg.name
  resource_group_name         = var.resource_group_name
  lifecycle {
    prevent_destroy = true
  }
}

# Subnet Association (only if explicitly enabled)
resource "azurerm_subnet_network_security_group_association" "nsg_association" {
  count = var.create_subnet_association && var.subnet_id != null ? 1 : 0

  subnet_id                 = var.subnet_id
  network_security_group_id = azurerm_network_security_group.nsg.id

  lifecycle {
    prevent_destroy = true
  }
} 