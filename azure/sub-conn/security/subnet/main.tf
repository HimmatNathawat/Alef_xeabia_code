# Data source to reference the existing VNet
data "azurerm_virtual_network" "sec_vnet" {
  name                = "vnet-sec"
  resource_group_name = "rg-security"
}

# Security VNet Subnets


module "sec_iaas_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-iaas"
  resource_group_name   = "rg-security"
  virtual_network_name  = data.azurerm_virtual_network.sec_vnet.name
  address_prefixes      = ["10.200.24.0/24"]
  } 
