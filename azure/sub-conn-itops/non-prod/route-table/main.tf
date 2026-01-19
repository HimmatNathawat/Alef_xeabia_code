# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
locals {
  tags = {
    Purpose     = "connectivity-infrastructure-itops"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }

  subnet_names = [
    "subnet-protected-a",
    "subnet-fw-ext",
    "subnet-app-gw",
    "subnet-ha-management",
    "subnet-fw-int",
    "subnet-loadbalancer",
    "subnet-ha-sync"
  ]
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------

# Resource Group
data "azurerm_resource_group" "rg_conn_itops_nprod" {
  name = "rg-conn-itops-nprod"
}

# Virtual Network
data "azurerm_virtual_network" "vnet_conn_itops_nprod" {
  name                = "vnet-conn-itops-nprod"
  resource_group_name = data.azurerm_resource_group.rg_conn_itops_nprod.name
}

# Dynamically fetch all 7 subnets
data "azurerm_subnet" "all" {
  for_each             = toset(local.subnet_names)
  name                 = each.key
  virtual_network_name = data.azurerm_virtual_network.vnet_conn_itops_nprod.name
  resource_group_name  = data.azurerm_resource_group.rg_conn_itops_nprod.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
module "rt_conn_itops_nprod" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-conn-itops-nprod"
  location            = data.azurerm_resource_group.rg_conn_itops_nprod.location
  resource_group_name = data.azurerm_resource_group.rg_conn_itops_nprod.name

  routes = [
    {
      name                   = "To-ILB"
      address_prefix         = "0.0.0.0/0"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.120"
    },
    {
      name                   = "To-VNet"
      address_prefix         = "10.213.8.0/21"
      next_hop_type          = "VnetLocal"
      next_hop_in_ip_address = null
    }
  ]

  tags = local.tags
}

# ------------------------------------------------------------
# Route Table Associations for All Subnets
# ------------------------------------------------------------
module "route_association_all" {
  for_each       = data.azurerm_subnet.all
  depends_on     = [module.rt_conn_itops_nprod]
  source         = "../../../../module/azure/route-table-association"
  subnet_id      = each.value.id
  route_table_id = module.rt_conn_itops_nprod.route_table_id
}
