locals {
  tags = {
    Purpose     = "gcc-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"   
  }
}

data "azurerm_resource_group" "rg_gcc" {
  name = "rg-gcc"
}

data "azurerm_virtual_network" "vnet_gcc" {
  name                = "vnet-gcc"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

# Workload Subnet
module "subnet_iaas" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-iaas"
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  address_prefixes     = ["10.202.0.0/24"]
}

# AKS Subnet
module "subnet_aks" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-aks"
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  address_prefixes     = ["10.202.1.0/24"]
}

# Application Gateway Subnet
module "subnet_lb" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-lb"
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  address_prefixes     = ["10.202.2.0/24"]
}

# mysql DB Subnet
module "subnet_mysql" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-mysql"
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  address_prefixes     = ["10.202.3.0/25"]

  # MySQL Flexible Server delegation
  delegations = [
    {
      name = "mysql-delegation"
      service_delegation = {
        name    = "Microsoft.DBforMySQL/flexibleServers"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  ]
}

# PostgreSQL DB Subnet
module "subnet_postgres" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-postgres"
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  address_prefixes     = ["10.202.3.128/25"]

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

# Function App Subnet
module "subnet_fapp" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-fapp"
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  address_prefixes     = ["10.202.5.0/25"]

  # Function App delegation
  delegations = [
    {
      name = "fapp-delegation"
      service_delegation = {
        name    = "Microsoft.Web/serverFarms"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  ]
}
