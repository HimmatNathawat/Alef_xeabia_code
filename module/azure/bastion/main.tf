locals {
  common_tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}

resource "azurerm_subnet" "bastion_subnet" {
  count                = var.create_subnet ? 1 : 0
  name                 = "AzureBastionSubnet" # This name is required for Azure Bastion
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.virtual_network_name
  address_prefixes     = [var.subnet_cidr]
}

resource "azurerm_public_ip" "bastion_pip" {
  name                = var.public_ip_name == "" ? "${var.bastion_name}-pip" : var.public_ip_name
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags

  lifecycle {
    ignore_changes = [tags["Created"]]
  }
}

resource "azurerm_bastion_host" "bastion" {
  name                   = var.bastion_name
  location               = var.location
  resource_group_name    = var.resource_group_name
  sku                    = var.sku
  copy_paste_enabled     = var.copy_paste_enabled
  file_copy_enabled      = var.file_copy_enabled
  shareable_link_enabled = var.shareable_link_enabled
  tunneling_enabled      = var.tunneling_enabled
  scale_units            = contains(["Standard", "Premium"], var.sku) ? var.scale_units : null

  ip_configuration {
    name                 = "configuration"
    subnet_id            = var.create_subnet ? azurerm_subnet.bastion_subnet[0].id : var.subnet_id
    public_ip_address_id = azurerm_public_ip.bastion_pip.id
  }

  tags = local.common_tags

  lifecycle {
    ignore_changes = [tags["Created"]]
  }
}
