locals {
  tags = {
    Purpose     = "itops-nonprod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}

# Data source to reference the existing VNet
data "azurerm_virtual_network" "itops_nprod_vnet" {
  name                = "vnet-itops-nprod"
  resource_group_name = "rg-itops-nprod"
}

# Workload Subnet
module "subnet-iaas" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-iaas"
  resource_group_name  = data.azurerm_virtual_network.itops_nprod_vnet.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.itops_nprod_vnet.name
  address_prefixes     = ["10.214.8.0/24"]
}

# AKS Subnet
module "subnet-aks" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-aks"
  resource_group_name  = data.azurerm_virtual_network.itops_nprod_vnet.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.itops_nprod_vnet.name
  address_prefixes     = ["10.214.9.0/24"]
}

# Application Gateway Subnet
module "subnet-lb" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-lb"
  resource_group_name  = data.azurerm_virtual_network.itops_nprod_vnet.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.itops_nprod_vnet.name
  address_prefixes     = ["10.214.10.0/24"]
}

# MySQL DB Subnet
module "subnet-mysql" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-mysql"
  resource_group_name  = data.azurerm_virtual_network.itops_nprod_vnet.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.itops_nprod_vnet.name
  address_prefixes     = ["10.214.11.0/25"]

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
module "subnet-postgres" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-postgres"
  resource_group_name  = data.azurerm_virtual_network.itops_nprod_vnet.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.itops_nprod_vnet.name
  address_prefixes     = ["10.214.11.128/25"]
  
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
module "subnet-fapp" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-fapp"
  resource_group_name  = data.azurerm_virtual_network.itops_nprod_vnet.resource_group_name
  virtual_network_name = data.azurerm_virtual_network.itops_nprod_vnet.name
  address_prefixes     = ["10.214.12.0/25"]
 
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