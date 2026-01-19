# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
# Tags applied to all resources created in this module
locals {
  tags = {
    Environment    = "Production"
    BIA            = "High"
    Build          = "Manual"
    CrownJewel     = "Yes"
    Data           = "Non-PII"
    Owner          = "Alef"
    Purpose        = "Application Gateway Production Firewall Routing"
  }
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------

# Fetch existing resource group where the route table will be deployed
data "azurerm_resource_group" "rg_gcc" {
  name = "rg-prod"
}

# Fetch existing virtual network for subnet and route configuration
data "azurerm_virtual_network" "vnet_gcc" {
  name                = "vnet-prod"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

# Fetch existing subnet for route table association
data "azurerm_subnet" "appgw_subnet" {
  name                 = "sub-app-gw"
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
# Creates a route table with specific routes
module "agw_prod_fw_rt" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "agw-prod-fw-rt"
  location            = data.azurerm_resource_group.rg_gcc.location
  resource_group_name = data.azurerm_resource_group.rg_gcc.name

routes = [
  {
    name                   = "agw"
    address_prefix         = "10.200.9.0/24"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = "10.200.9.120"
  },
  {
    name                   = "gcc-fw"
    address_prefix         = "10.202.0.0/21"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = "10.200.9.120"
  },
  {
    name                   = "ibdaa-fw"
    address_prefix         = "10.209.0.0/21"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = "10.200.9.120"
  },
  {
    name                   = "vpn"
    address_prefix         = "10.212.134.0/23"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = "10.200.9.120"
  }
]

  tags = local.tags
}


# ------------------------------------------------------------
# Route Table Association Module
# ------------------------------------------------------------
# Associates the created route table with a specific subnet
module "iaas_route_association" {
  depends_on = [module.agw_prod_fw_rt]
  source     = "../../../../module/azure/route-table-association"

  subnet_id      = data.azurerm_subnet.appgw_subnet.id
  route_table_id = module.agw_prod_fw_rt.route_table_id
}
