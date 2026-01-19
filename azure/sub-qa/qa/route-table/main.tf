# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
# Tags applied to all resources created in this module
locals {
  tags = {
    Purpose     = "qa-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "QA"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
    Cost_Center = "QA001"
  }

  # Subnets to associate with rt-qa route table
  subnet_names = [
    "subnet-iaas",
    "subnet-aks",
    "subnet-aks-ccl",
    "subnet-lb",
    "subnet-mysql",
    "subnet-postgres"
    # Note: subnet-fapp does not have a route table association in Azure
  ]
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------

# Fetch existing resource group where the route table will be deployed
data "azurerm_resource_group" "rg_qa" {
  name = "rg-qa"
}

# Fetch existing virtual network for subnet and route configuration
data "azurerm_virtual_network" "vnet_qa" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}

# Fetch existing route table rt-qa-1 (used by subnet-iaas)
data "azurerm_route_table" "rt_qa_1" {
  name                = "rt-qa-1"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}

# Dynamically fetch all 7 subnets
data "azurerm_subnet" "all" {
  for_each             = toset(local.subnet_names)
  name                 = each.key
  virtual_network_name = data.azurerm_virtual_network.vnet_qa.name
  resource_group_name  = data.azurerm_resource_group.rg_qa.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
# Creates a route table with specific routes
module "rt_qa" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-qa"
  location            = data.azurerm_resource_group.rg_qa.location
  resource_group_name = data.azurerm_resource_group.rg_qa.name

  # Define routes
  routes = [
    {
      # Route traffic to a peered VNet or internal network (10.206.0.0/21)
      # VnetLocal automatically handles routing within the same VNet or peered VNet
      name                   = "To-VNet"
      address_prefix         = "10.206.0.0/21"
      next_hop_type          = "VnetLocal"
      next_hop_in_ip_address = null
    },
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
      name                   = "aws-ccl-perf"
      address_prefix         = "172.31.0.0/16"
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
# Route Table Associations for All Subnets
# ------------------------------------------------------------
# Most subnets use rt-qa, but subnet-iaas uses rt-qa-1
module "route_association_all" {
  for_each = data.azurerm_subnet.all
  depends_on = [
    module.rt_qa,
    data.azurerm_route_table.rt_qa_1
  ]
  source         = "../../../../module/azure/route-table-association"
  subnet_id      = each.value.id
  # subnet-iaas is associated with rt-qa-1, all others use rt-qa
  route_table_id = each.key == "subnet-iaas" ? data.azurerm_route_table.rt_qa_1.id : module.rt_qa.route_table_id
}
