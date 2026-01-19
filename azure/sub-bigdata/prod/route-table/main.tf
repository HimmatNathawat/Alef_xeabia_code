# ------------------------------------------------------------
# Local Tags
# ------------------------------------------------------------
# Tags applied to all resources created in this module
locals {
  tags = {
    Purpose     = "routing-bigdata-prod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }

  subnet_names = [
    "subnet-iaas",
    "subnet-databricks-private",
    "subnet-databricks-public",
    "subnet-aks",
    "subnet-webapp"
  ]
}

# ------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------

# Fetch existing resource group where the route table will be deployed
data "azurerm_resource_group" "rg_bg_prod" {
  name = "rg-bg-prod"
}

# Fetch existing virtual network for subnet and route configuration
data "azurerm_virtual_network" "vnet_bg_prod" {
  name                = "vnet-bg-prod"
  resource_group_name = data.azurerm_resource_group.rg_bg_prod.name
}

data "azurerm_subnet" "bg_prod_subnets" {
  for_each = toset(local.subnet_names)

  name                 = each.value
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_prod.name
  resource_group_name  = data.azurerm_resource_group.rg_bg_prod.name
}

# ------------------------------------------------------------
# Route Table Module
# ------------------------------------------------------------
# Creates a route table with specific routes
module "rt_bg_prod" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "rt-bg-prod"
  location            = data.azurerm_resource_group.rg_bg_prod.location
  resource_group_name = data.azurerm_resource_group.rg_bg_prod.name

  # Define routes
  routes = [
    {
      # Route all outbound traffic (0.0.0.0/0) to Internal Load Balancer
      name                   = "To-ILB"
      address_prefix         = "0.0.0.0/0"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.9.120" # ILB IP
    },
    # Service tag routes → Internet
    {
      name                   = "Storage"
      address_prefix         = "Storage"
      next_hop_type          = "Internet"
      next_hop_in_ip_address = null
    },
    {
      name                   = "Sql"
      address_prefix         = "Sql"
      next_hop_type          = "Internet"
      next_hop_in_ip_address = null
    },
    {
      name                   = "EventHub"
      address_prefix         = "EventHub"
      next_hop_type          = "Internet"
      next_hop_in_ip_address = null
    },
    {
      name                   = "AzureDatabricks"
      address_prefix         = "AzureDatabricks"
      next_hop_type          = "Internet"
      next_hop_in_ip_address = null
    },
    # VPN and connectivity routes via virtual appliance
    {
      name                   = "Alef-VPN"
      address_prefix         = "10.212.134.0/23"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.9.120"
    },
    {
      name                   = "bg-prod-to-Devops"
      address_prefix         = "10.217.0.0/21"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.9.120"
    },
    # Azure ↔ AWS / On-prem routes via firewall
    {
      name                   = "bgazure-awsredshift-prod"
      address_prefix         = "192.168.24.0/22"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.9.4"
    },
    {
      name                   = "bgazure-awspostgress-prod"
      address_prefix         = "10.16.0.0/16"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.9.4"
    }
  ]

  # Apply consistent tags to the route table
  tags = local.tags
}

module "route_table_associations" {
  depends_on = [module.rt_bg_prod]
  source     = "../../../../module/azure/route-table-association"

  for_each = data.azurerm_subnet.bg_prod_subnets

  subnet_id      = each.value.id
  route_table_id = module.rt_bg_prod.route_table_id
}
