locals {
  tags = {
    Purpose     = "subnet-bigdata-nonprod"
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

# Workload Subnet
module "subnet-iaas" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-iaas"
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  address_prefixes     = ["10.210.0.0/24"]

}

# Databricks Private Subnet
module "subnet-databricks-private" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-databricks-private"
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  address_prefixes     = ["10.210.1.0/24"]

  delegations = [
    {
      name = "databricks-private-delegation"
      service_delegation = {
        name    = "Microsoft.Databricks/workspaces"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  ]
}

# Databricks Public Subnet
module "subnet-databricks-public" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-databricks-public"
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  address_prefixes     = ["10.210.2.0/24"]

  delegations = [
    {
      name = "databricks-public-delegation"
      service_delegation = {
        name    = "Microsoft.Databricks/workspaces"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  ]
}

# PostgreSQL DB Subnet
module "subnet-postgres" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-postgres"
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  address_prefixes     = ["10.210.3.0/25"]

  # PostgreSQL Flexible Server delegation
  delegations = [
    {
      name = "postgres-delegation"
      service_delegation = {
        name    = "Microsoft.DBforPostgreSQL/flexibleServers"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  ]
}

module "subnet-webapp-outbound" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-webapp"
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  address_prefixes     = ["10.210.3.128/25"]

  # Web App VNet Integration delegation
  delegations = [
    {
      name = "webapp-delegation"
      service_delegation = {
        name    = "Microsoft.Web/serverFarms"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  ]
}
