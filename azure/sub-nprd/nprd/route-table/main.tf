# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
# Tags applied to all resources created in this module
locals {
  tags = {
    Purpose     = "routing-nprd-nonprod"
    Owner       = "alef"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

locals {
  subnet_names = [
    "subnet-iaas",
    "subnet-aks",
    "subnet-mysql"
  ]
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------

# Fetch existing resource group where the route table will be deployed
data "azurerm_resource_group" "rg_nprd" {
  name = "rg-nprd"
}

# Fetch existing virtual network for subnet and route configuration
data "azurerm_virtual_network" "nprd_vnet" {
  name                = "vnet-nprd"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

# Dynamically fetch required subnets via local list
data "azurerm_subnet" "all" {
  for_each             = toset(local.subnet_names)
  name                 = each.key
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
# Creates a route table with specific routes
module "nprd_rt" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-nprd"
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name

  # Define routes (as per requested list)
  routes = [
    {
      name                   = "all-firewall"
      address_prefix         = "0.0.0.0/0"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.120"
    },
    {
      name                   = "aws-azure"
      address_prefix         = "172.22.0.0/16"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.120.1.4"
    },
    {
      name                   = "aws-azure1"
      address_prefix         = "10.9.0.0/16"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.120.1.4"
    },
    {
      name                   = "aws-devops"
      address_prefix         = "10.46.0.0/18"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.4"
    },
    {
      name                   = "nprd-ilpprod"
      address_prefix         = "10.246.37.0/24"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.4"
    },
    {
      name                   = "vpnroute-p2s"
      address_prefix         = "10.212.134.0/24"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.4"
    }
  ]

  # Apply consistent tags to the route table
  tags = local.tags
}

# ------------------------------------------------------------
# Route Table Association Module
# ------------------------------------------------------------
# Associate the route table with all subnets from locals
module "route_association_all" {
  for_each   = data.azurerm_subnet.all
  depends_on = [module.nprd_rt]
  source     = "../../../../module/azure/route-table-association"

  subnet_id      = each.value.id
  route_table_id = module.nprd_rt.route_table_id
}
