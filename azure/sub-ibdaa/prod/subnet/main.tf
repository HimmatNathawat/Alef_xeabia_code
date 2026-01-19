locals {
  tags = {
    Purpose     = "subnet-ibdaa-prod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

data "azurerm_resource_group" "rg_ibdaa_prod" {
  name = "rg-ibdaa-prod"
}

data "azurerm_virtual_network" "vnet_ibdaa_prod" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name
}

# IAAS Subnet
module "subnet_iaas" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-iaas"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_prod.name
  address_prefixes     = ["10.209.0.0/24"]
}

# AKS Subnet
module "subnet_aks" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-aks"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_prod.name
  address_prefixes     = ["10.209.1.0/24"]
}

# AKS Subnet
module "subnet_aks_perf" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-aks-perf"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_prod.name
  address_prefixes     = ["10.209.5.0/24"]
}
# AKS Subnet
module "subnet_aks_api" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-aks-api"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_prod.name
  address_prefixes     = ["10.209.4.0/24"]
}

# Load Balancer Subnet
module "subnet_lb" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-lb"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_prod.name
  address_prefixes     = ["10.209.2.0/24"]
}

# MySQL Subnet (Delegated)
module "subnet_mysql" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-mysql"
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_prod.name
  address_prefixes     = ["10.209.3.0/25"]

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
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_prod.name
  address_prefixes     = ["10.209.3.128/25"]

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
