# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
# Tags applied to all resources created in this module
locals {
  tags = {
    Purpose     = "cx-nonprod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------

# Fetch existing resource group where the route table will be deployed
data "azurerm_resource_group" "rg_cx_nprd" {
  name = "rg-cx-nprd"
}

# Fetch existing virtual network for subnet and route configuration
data "azurerm_virtual_network" "vnet_cx_nprd" {
  name                = "vnet-cx-nprd"
  resource_group_name = data.azurerm_resource_group.rg_cx_nprd.name
}

# Fetch existing subnet for route table association
data "azurerm_subnet" "iaas_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_cx_nprd.name
  resource_group_name  = data.azurerm_resource_group.rg_cx_nprd.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
# Creates a route table with specific routes
module "rt_cx_nprd" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-cx-nprd"
  location            = data.azurerm_resource_group.rg_cx_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_cx_nprd.name

  # Define routes
  routes = [
    {
      # Route traffic to a peered VNet or internal network (10.210.0.0/21)
      # VnetLocal automatically handles routing within the same VNet or peered VNet
      name                   = "To-VNet"
      address_prefix         = "10.215.8.0/21"
      next_hop_type          = "VnetLocal"
      next_hop_in_ip_address = null
    }
  ]

  # Apply consistent tags to the route table
  tags = local.tags
}

# ------------------------------------------------------------
# Route Table Association Module
# ------------------------------------------------------------
# Associates the created route table with a specific subnet
module "iaas_route_association" {
  depends_on = [module.rt_cx_nprd] # Ensure route table is created first
  source     = "../../../../module/azure/route-table-association"

  subnet_id      = data.azurerm_subnet.iaas_subnet.id
  route_table_id = module.rt_cx_nprd.route_table_id
}
