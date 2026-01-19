
# Data source to reference the existing VNet
data "azurerm_virtual_network" "ina_fw_vnet" {
  name                = "vnet-ina"
  resource_group_name = "rg-ina"
}

# INA Firewall VNet Subnets

module "ina_fw_firewall_internal_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-fw-int"
  resource_group_name   = "rg-ina"
  virtual_network_name  = data.azurerm_virtual_network.ina_fw_vnet.name
  address_prefixes      = ["10.200.16.128/25"]
}

module "ina_fw_firewall_external_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-fw-ext"
  resource_group_name   = "rg-ina"
  virtual_network_name  = data.azurerm_virtual_network.ina_fw_vnet.name
  address_prefixes      = ["10.200.16.0/25"]
} 

module "ina_fw_appgw_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-appgw"
  resource_group_name   = "rg-ina"
  virtual_network_name  = data.azurerm_virtual_network.ina_fw_vnet.name
  address_prefixes      = ["10.200.17.0/24"]
} 

module "ina_fw_protected_a_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-fw-protected"
  resource_group_name   = "rg-ina"
  virtual_network_name  = data.azurerm_virtual_network.ina_fw_vnet.name
  address_prefixes      = ["10.200.19.0/25"]
} 

module "ina_fw_ha_sync_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-ha-sync"
  resource_group_name   = "rg-ina"
  virtual_network_name  = data.azurerm_virtual_network.ina_fw_vnet.name
  address_prefixes      = ["10.200.18.0/25"]
} 

module "ina_fw_ha_management_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-ha-management"
  resource_group_name   = "rg-ina"
  virtual_network_name  = data.azurerm_virtual_network.ina_fw_vnet.name
  address_prefixes      = ["10.200.18.128/25"]
} 
module "ina_fw_load_balancer_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-load-balancer"
  resource_group_name   = "rg-ina"
  virtual_network_name  = data.azurerm_virtual_network.ina_fw_vnet.name
  address_prefixes      = ["10.200.19.128/25"]
} 
