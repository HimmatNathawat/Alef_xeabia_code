locals {
  tags = {
    Purpose     = "bastion-nprod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "app-gateway"
    Integration = "app-gateway"
  }
}

data "azurerm_resource_group" "nprod" {
  name = "rg-nprod"
}

data "azurerm_virtual_network" "nprod" {
  name                = "vnet-nprod"
  resource_group_name = data.azurerm_resource_group.nprod.name
}

module "bastion" {
  source = "../../../../module/azure/bastion"

  bastion_name        = "bastion-nprod"
  location            = data.azurerm_resource_group.nprod.location
  resource_group_name = data.azurerm_resource_group.nprod.name

  create_subnet        = true
  virtual_network_name = data.azurerm_virtual_network.nprod.name
  subnet_cidr          = "10.200.5.0/26"

  sku                    = "Premium"
  copy_paste_enabled     = true
  file_copy_enabled      = true
  shareable_link_enabled = true
  tunneling_enabled      = true
  scale_units            = 2

  tags = local.tags
}
