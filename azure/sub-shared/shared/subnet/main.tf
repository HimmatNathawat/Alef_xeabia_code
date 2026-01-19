
# Data source to reference the existing VNet
data "azurerm_virtual_network" "vnet_shared" {
  name                = "vnet-shared"
  resource_group_name = "rg-shared"
}

# Workload Subnet

module "subnet-iaas" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-iaas"
  resource_group_name   = "rg-shared"
  virtual_network_name  = data.azurerm_virtual_network.vnet_shared.name
  address_prefixes      = ["10.203.0.0/24"]
}

# aks Subnet
module "subnet_aks" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-aks"
  resource_group_name   = "rg-shared"
  virtual_network_name  = data.azurerm_virtual_network.vnet_shared.name
  address_prefixes      = ["10.203.1.0/24"]
} 

# lb Subnet
module "subnet_lb" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-lb"
  resource_group_name   = "rg-shared"
  virtual_network_name  = data.azurerm_virtual_network.vnet_shared.name
  address_prefixes      = ["10.203.2.0/24"]
} 

# db Subnet
module "subnet_db" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-db"
  resource_group_name   = "rg-shared"
  virtual_network_name  = data.azurerm_virtual_network.vnet_shared.name
  address_prefixes      = ["10.203.3.0/24"]
} 

