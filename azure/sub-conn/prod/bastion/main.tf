locals {
  tags = {
    Purpose     = "bastion-prod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "app-gateway"
    Integration = "app-gateway"
  }
}

data "azurerm_resource_group" "prod" {
  name = "rg-prod"
}

data "azurerm_virtual_network" "prod" {
  name                = "vnet-prod"
  resource_group_name = data.azurerm_resource_group.prod.name
}

module "bastion" {
  source = "../../../../module/azure/bastion"

  bastion_name        = "bastion-prod"
  location            = data.azurerm_resource_group.prod.location
  resource_group_name = data.azurerm_resource_group.prod.name

  create_subnet        = true
  virtual_network_name = data.azurerm_virtual_network.prod.name
  subnet_cidr          = "10.200.13.0/26"

  sku                    = "Premium"
  copy_paste_enabled     = true
  file_copy_enabled      = true
  shareable_link_enabled = true
  tunneling_enabled      = true
  scale_units            = 2

  tags = local.tags
}

