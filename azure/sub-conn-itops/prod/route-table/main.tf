# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
# Tags applied to all resources created in this module
locals {
  tags = {
    Purpose     = "connectivity-infrastructure-itops"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

locals {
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

# Fetch existing resource group where the route table will be deployed
data "azurerm_resource_group" "rg_conn_itops_prod" {
  name = "rg-conn-itops-prod"
}

# Fetch existing virtual network for subnet and route configuration
data "azurerm_virtual_network" "vnet_conn_itops_prod" {
  name                = "vnet-conn-itops-prod"
  resource_group_name = data.azurerm_resource_group.rg_conn_itops_prod.name
}

# Dynamically fetch all subnets using for_each
data "azurerm_subnet" "all" {
  for_each             = toset(local.subnet_names)
  name                 = each.key
  virtual_network_name = data.azurerm_virtual_network.vnet_conn_itops_prod.name
  resource_group_name  = data.azurerm_resource_group.rg_conn_itops_prod.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
# Creates a route table with specific routes
module "rt_conn_itops_prod" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-conn-itops-prod"
  location            = data.azurerm_resource_group.rg_conn_itops_prod.location
  resource_group_name = data.azurerm_resource_group.rg_conn_itops_prod.name

  # Define routes
  routes = [
    {
      # Route all outbound traffic (0.0.0.0/0) to Internal Load Balancer
      name                   = "To-ILB"
      address_prefix         = "0.0.0.0/0"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.120" # ILB IP
    },
    {
      # Route traffic to a peered VNet or internal network (10.213.0.0/21)
      # VnetLocal automatically handles routing within the same VNet or peered VNet
      name                   = "To-VNet"
      address_prefix         = "10.213.0.0/21"
      next_hop_type          = "VnetLocal"
      next_hop_in_ip_address = null
    }
  ]

  # Apply consistent tags to the route table
  tags = local.tags
}

# Single loop to associate route table with all subnets
module "route_association_all" {
  for_each       = data.azurerm_subnet.all
  depends_on     = [module.rt_conn_itops_prod]
  source         = "../../../../module/azure/route-table-association"
  subnet_id      = each.value.id
  route_table_id = module.rt_conn_itops_prod.route_table_id
}
