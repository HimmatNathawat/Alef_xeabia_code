locals {
  tags = {
    Purpose     = "routing-bigdata-nonprod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "rg_nprd" {
  name = "rg-bg-nprod"
}

data "azurerm_virtual_network" "nprd_vnet" {
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_subnet" "postgres_subnet" {
  name                 = "subnet-postgres"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
}

module "subnet_postgres_nsg" {
  source              = "../../../../module/azure/nsg"
  name                = "subnet-postgres-nsg-bg-nprod"
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  subnet_id           = data.azurerm_subnet.postgres_subnet.id
  security_rules = [
    {
      name                       = "Allow-PostgreSQL-5432"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "5432"
      source_address_prefix      = "10.210.0.0/21"
      destination_address_prefix = "*"
      description                = "Allow PostgreSQL access from 10.210.0.0/16"
    }
  ]
  tags = local.tags
}
