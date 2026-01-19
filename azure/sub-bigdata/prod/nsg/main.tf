locals {
  tags = {
    Purpose     = "routing-bigdata-prod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "rg_prod" {
  name = "rg-bg-prod"
}

data "azurerm_virtual_network" "prod_vnet" {
  name                = "vnet-bg-prod"
  resource_group_name = data.azurerm_resource_group.rg_prod.name
}

data "azurerm_subnet" "postgres_subnet" {
  name                 = "subnet-postgres"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_prod.name
}

module "subnet_postgres_nsg" {
  source              = "../../../../module/azure/nsg"
  name                = "subnet-postgres-nsg-bg-prod"
  location            = data.azurerm_resource_group.rg_prod.location
  resource_group_name = data.azurerm_resource_group.rg_prod.name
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
      source_address_prefix      = "10.210.8.0/21"
      destination_address_prefix = "*"
      description                = "Allow PostgreSQL access from 10.210.8.0/21"
    }
  ]
  tags = local.tags
}
