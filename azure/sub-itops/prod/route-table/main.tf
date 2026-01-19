# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
# Tags applied to all resources created in this module
locals {
  tags = {
    Purpose     = "itops-prod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------

# Fetch existing resource group where the route table will be deployed
data "azurerm_resource_group" "rg_itops_prod" {
  name = "rg-itops-prod"
}

# Fetch existing virtual network for subnet and route configuration
data "azurerm_virtual_network" "vnet_itops_prod" {
  name                = "vnet-itops-prod"
  resource_group_name = data.azurerm_resource_group.rg_itops_prod.name
}

# Fetch existing subnet for route table association
data "azurerm_subnet" "iaas_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_itops_prod.name
  resource_group_name  = data.azurerm_resource_group.rg_itops_prod.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
# Creates a route table with specific routes
module "rt_itops_prod" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-itops-prod"
  location            = data.azurerm_resource_group.rg_itops_prod.location
  resource_group_name = data.azurerm_resource_group.rg_itops_prod.name

  # Define routes
  routes = [
    {
      # Route traffic to a peered VNet or internal network (10.214.8.0/21)
      # VnetLocal automatically handles routing within the same VNet or peered VNet
      name                   = "To-VNet"
      address_prefix         = "10.214.0.0/21"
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
  depends_on = [module.rt_itops_prod] # Ensure route table is created first
  source     = "../../../../module/azure/route-table-association"

  subnet_id      = data.azurerm_subnet.iaas_subnet.id
  route_table_id = module.rt_itops_prod.route_table_id
}
