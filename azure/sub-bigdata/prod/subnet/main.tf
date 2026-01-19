locals {
  tags = {
    Purpose     = "subnet-bigdata-prod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "rg_bg_prod" {
  name = "rg-bg-prod"
}

data "azurerm_virtual_network" "vnet_bg_prod" {
  name                = "vnet-bg-prod"
  resource_group_name = data.azurerm_resource_group.rg_bg_prod.name
}

# Workload Subnet
module "subnet-iaas" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-iaas"
  resource_group_name  = data.azurerm_resource_group.rg_bg_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_prod.name
  address_prefixes     = ["10.210.8.0/24"]
}

# Databricks Private Subnet
module "subnet-databricks-private" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-databricks-private"
  resource_group_name  = data.azurerm_resource_group.rg_bg_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_prod.name
  address_prefixes     = ["10.210.9.0/24"]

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
  resource_group_name  = data.azurerm_resource_group.rg_bg_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_prod.name
  address_prefixes     = ["10.210.10.0/24"]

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
  resource_group_name  = data.azurerm_resource_group.rg_bg_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_prod.name
  address_prefixes     = ["10.210.11.0/25"]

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

module "subnet-webapp" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-webapp"
  resource_group_name  = data.azurerm_resource_group.rg_bg_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_prod.name
  address_prefixes     = ["10.210.11.128/25"]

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

# AKS Subnet
module "subnet-aks" {
  source               = "../../../../module/azure/subnet"
  subnet_name          = "subnet-aks"
  resource_group_name  = data.azurerm_resource_group.rg_bg_prod.name
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_prod.name
  address_prefixes     = ["10.210.12.0/24"]
}
