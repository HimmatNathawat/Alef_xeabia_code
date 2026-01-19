# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
locals {
  tags = {
    Purpose     = "INA-fw-vnet"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production-INA"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }

  subnet_names = [
    "subnet-fw-protected",
    "subnet-fw-ext",
    "subnet-appgw",
    "subnet-ha-management",
    "subnet-fw-int",
    "subnet-load-balancer",
    "subnet-ha-sync"
  ]
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------
data "azurerm_resource_group" "rg_ina" {
  name = "rg-ina"
}

data "azurerm_virtual_network" "vnet_ina" {
  name                = "vnet-ina"
  resource_group_name = data.azurerm_resource_group.rg_ina.name
}

# Dynamically fetch all subnets
data "azurerm_subnet" "all" {
  for_each             = toset(local.subnet_names)
  name                 = each.key
  virtual_network_name = data.azurerm_virtual_network.vnet_ina.name
  resource_group_name  = data.azurerm_resource_group.rg_ina.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
module "rt_ina" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-ina"
  location            = data.azurerm_resource_group.rg_ina.location
  resource_group_name = data.azurerm_resource_group.rg_ina.name

  routes = [
    {
      name                   = "To-ILB"
      address_prefix         = "0.0.0.0/0"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.120"
    },
    {
      name                   = "To-VNet"
      address_prefix         = "10.200.16.0/21"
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
  depends_on     = [module.rt_ina]
  source         = "../../../../module/azure/route-table-association"
  subnet_id      = each.value.id
  route_table_id = module.rt_ina.route_table_id
}
