# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
# Tags applied to all resources created in this module
#drift check
locals {
  tags = {
    Purpose     = "routing-ibdaa-nonprod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------

# Fetch existing resource group where the route table will be deployed
data "azurerm_resource_group" "rg_ibdaa_nprod" {
  name = "rg-ibdaa-nprod"
}

# Fetch existing virtual network for subnet and route configuration
data "azurerm_virtual_network" "vnet_ibdaa_nprod" {
  name                = "vnet-ibdaa-nprod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_nprod.name
}

# Fetch existing subnet for route table association
data "azurerm_subnet" "iaas_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_nprod.name
}
# Fetch existing subnet for route table association
data "azurerm_subnet" "aks01_subnet" {
  name                 = "subnet-aks01"
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_nprod.name
}


# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
# Creates a route table with specific routes
module "rt_ibdaa_nprod" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-ibdaa-nprod"
  location            = data.azurerm_resource_group.rg_ibdaa_nprod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_nprod.name

  # Define routes
  routes = [
    {
      # Default route to firewall for all other traffic
      name                   = "default-firewall"
      address_prefix         = "0.0.0.0/0"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.120"
    },
    {
      # Route traffic to a peered VNet or internal network (10.209.8.0/21)
      # VnetLocal automatically handles routing within the same VNet or peered VNet
      name                   = "To-VNet"
      address_prefix         = "10.209.8.0/21"
      next_hop_type          = "VnetLocal"
      next_hop_in_ip_address = null
    },
    {
      # Route traffic to a peered VNet or internal network (10.209.12.0/21)
      # VnetLocal automatically handles routing within the same VNet or peered VNet
      name                   = "aks01-To-VNet"
      address_prefix         = "10.209.12.128/25"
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
# Note: iaas_route_association is disabled as it's managed outside Terraform
module "iaas_route_association" {
  depends_on = [module.rt_ibdaa_nprod] # Ensure route table is created first
  source     = "../../../../module/azure/route-table-association"

  subnet_id          = data.azurerm_subnet.iaas_subnet.id
  route_table_id     = module.rt_ibdaa_nprod.route_table_id
  create_association = false # Disabled - managed outside Terraform
}

module "aks_route_association" {
  depends_on = [module.rt_ibdaa_nprod] # Ensure route table is created first
  source     = "../../../../module/azure/route-table-association"

  subnet_id      = data.azurerm_subnet.aks01_subnet.id
  route_table_id = module.rt_ibdaa_nprod.route_table_id
}
