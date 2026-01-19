# Data source to reference the existing VNet
data "azurerm_virtual_network" "devops_vnet" {
  name                = "vnet-devops"
  resource_group_name = "rg-devops"
}

locals {
  tags = {
    Purpose     = "devops"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}

# IAAS Subnet
module "devops_iaas_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-iaas"
  resource_group_name   = "rg-devops"
  virtual_network_name  = data.azurerm_virtual_network.devops_vnet.name
  address_prefixes      = ["10.217.0.0/24"]
}

# AKS Subnet
module "devops_aks_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-aks"
  resource_group_name   = "rg-devops"
  virtual_network_name  = data.azurerm_virtual_network.devops_vnet.name
  address_prefixes      = ["10.217.1.0/24"]
}

# Load Balancer Subnet
module "devops_loadbalancer_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-loadbalancer"
  resource_group_name   = "rg-devops"
  virtual_network_name  = data.azurerm_virtual_network.devops_vnet.name
  address_prefixes      = ["10.217.2.0/24"]
}

# DB Subnet
module "devops_db_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-db"
  resource_group_name   = "rg-devops"
  virtual_network_name  = data.azurerm_virtual_network.devops_vnet.name
  address_prefixes      = ["10.217.3.0/24"]
}
