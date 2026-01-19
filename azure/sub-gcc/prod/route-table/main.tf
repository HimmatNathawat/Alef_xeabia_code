# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
# Tags applied to all resources created in this module
locals {
  tags = {
    Purpose     = "routing-gcc-prod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------

# Fetch existing resource group where the route table will be deployed
data "azurerm_resource_group" "rg_gcc" {
  name = "rg-gcc"
}

# Fetch existing virtual network for subnet and route configuration
data "azurerm_virtual_network" "vnet_gcc" {
  name                = "vnet-gcc"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

# Fetch existing subnet for route table association
data "azurerm_subnet" "iaas_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
# Creates a route table with specific routes
module "rt_gcc" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-gcc"
  location            = data.azurerm_resource_group.rg_gcc.location
  resource_group_name = data.azurerm_resource_group.rg_gcc.name

  # Define routes
  routes = [
    {
      name                   = "alltofirewall"
      address_prefix         = "0.0.0.0/0"
      next_hop_in_ip_address = "10.200.9.120"
      next_hop_type          = "VirtualAppliance"
    },
    {
      name                   = "apgw-firewall"
      address_prefix         = "10.200.10.0/24"
      next_hop_in_ip_address = "10.200.9.120"
      next_hop_type          = "VirtualAppliance"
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
  depends_on = [module.rt_gcc] # Ensure route table is created first
  source     = "../../../../module/azure/route-table-association"

  subnet_id      = data.azurerm_subnet.iaas_subnet.id
  route_table_id = module.rt_gcc.route_table_id
}
