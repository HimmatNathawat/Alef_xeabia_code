locals {
  tags = {
    Purpose     = "subnet-ibdaa-nprd-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

data "azurerm_resource_group" "rg_ibdaa_nprod" {
  name = "rg-ibdaa-nprod"
}

data "azurerm_virtual_network" "vnet_ibdaa_nprod" {
  name                = "vnet-ibdaa-nprod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_nprod.name
}

# IAAS Subnet
module "subnet_iaas" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-iaas"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_nprod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  address_prefixes     = ["10.209.8.0/24"]
}

# AKS Subnet
module "subnet_aks" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-aks"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_nprod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  address_prefixes     = ["10.209.9.0/24"]
}

# Load Balancer Subnet
module "subnet_lb" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-lb"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_nprod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  address_prefixes     = ["10.209.10.0/24"]
}

# MySQL Subnet (Delegated)
module "subnet_mysql" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-mysql"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_nprod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  address_prefixes     = ["10.209.11.0/25"]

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

# Function App Subnet (Delegated)
module "subnet_fapp" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-fapp"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_nprod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  address_prefixes     = ["10.209.11.128/25"]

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

# automatic aks Subnet (Delegated)
module "subnet01_aks" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-aks01"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_nprod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  address_prefixes     = ["10.209.12.128/25"]

  delegations = [
    {
      name = "aks-delegation"
      service_delegation = {
        name    = "Microsoft.ContainerService/managedClusters"
        actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
      }
    }
  ]
}
