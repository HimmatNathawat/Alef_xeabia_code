# Data source to reference the existing VNet
data "azurerm_virtual_network" "nprod_vnet" {
  name                = "vnet-nprod"
  resource_group_name = "rg-nprod"
}

locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}


# Route Table nprod-hub-rt - App Gateway Route Table
module "nprod_hub_rt" {
  source = "../../../../module/azure/route-table"
  
  route_table_name    = "nprod-hub-rt"
  location            = "uaenorth"
  resource_group_name = "rg-nprod"
  
  routes = [
    {
      name                   = "aws-devops"
      address_prefix         = "10.46.0.0/16"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.120"
    },
    {
      name                   = "vpnaws"
      address_prefix         = "10.212.134.0/24"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.4"
    },
    {
      name                   = "onpremfw"
      address_prefix         = "10.10.89.0/24"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.120"
    },
    {
      name                   = "onpremfw1"
      address_prefix         = "10.10.20.0/24"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.120"
    },
    {
      name                   = "fw_mgmt"
      address_prefix         = "10.200.2.0/25"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.1.120"
    }
  ]
  
  tags = {
    BIA         = "Medium"
    Build       = "Manual"
    Created     = "05-aug-2025"
    CrownJewel  = "No"
    Data        = "Non-PII"
    Environment = "Connectivty"
    ModifiedBy  = "OpenTofu"
    Owner       = "infra"
    Purpose     = "appgw-nprod"
  }
}
# Non-Production VNet Subnets
module "nprod_internal_firewall_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-fw-int"
  resource_group_name   = "rg-nprod"
  virtual_network_name  = data.azurerm_virtual_network.nprod_vnet.name
  address_prefixes      = ["10.200.1.0/25"]
}

module "nprod_external_firewall_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-fw-ext"
  resource_group_name   = "rg-nprod"
  virtual_network_name  = data.azurerm_virtual_network.nprod_vnet.name
  address_prefixes      = ["10.200.0.128/25"]
}

module "nprod_app_gateway_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-app-gw"
  resource_group_name   = "rg-nprod"
  virtual_network_name  = data.azurerm_virtual_network.nprod_vnet.name
  address_prefixes      = ["10.200.3.0/24"]
}

module "nprod_protected_A_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-protected-A"
  resource_group_name   = "rg-nprod"
  virtual_network_name  = data.azurerm_virtual_network.nprod_vnet.name
  address_prefixes      = ["10.200.2.128/25"]
}

module "nprod_availability_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-availability"
  resource_group_name   = "rg-nprod"
  virtual_network_name  = data.azurerm_virtual_network.nprod_vnet.name
  address_prefixes      = ["10.200.6.0/23"]
}

module "nprod_firewall_ha_sync_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-fw-ha-sync"
  resource_group_name   = "rg-nprod"
  virtual_network_name  = data.azurerm_virtual_network.nprod_vnet.name
  address_prefixes      = ["10.200.1.128/25"]
}

module "nprod_firewall_ha_management_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-fw-ha-management"
  resource_group_name   = "rg-nprod"
  virtual_network_name  = data.azurerm_virtual_network.nprod_vnet.name
  address_prefixes      = ["10.200.2.0/25"]
}

module "nprod_iaas_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-iaas"
  resource_group_name   = "rg-nprod"
  virtual_network_name  = data.azurerm_virtual_network.nprod_vnet.name
  address_prefixes      = ["10.200.4.0/24"]
}

module "nprod_loadbalancer_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "sub-loadbalancer"
  resource_group_name   = "rg-nprod"
  virtual_network_name  = data.azurerm_virtual_network.nprod_vnet.name
  address_prefixes      = ["10.200.0.0/25"]
} 


# IaaS Subnet - ROUTES through rttestsujeeth (App Gateway Route Table)
module "iaas_route_association" {
  source = "../../../../module/azure/route-table-association"
  
  subnet_id      = module.nprod_iaas_subnet.subnet_id
  route_table_id = module.nprod_hub_rt.route_table_id
}

# App Gateway Subnet - ROUTES through rttestsujeeth (App Gateway Route Table)
module "app_gateway_route_association" {
  source = "../../../../module/azure/route-table-association"
  
  subnet_id      = module.nprod_app_gateway_subnet.subnet_id
  route_table_id = module.nprod_hub_rt.route_table_id
}

# Firewall HA Management Subnet - ROUTES through rttestsujeeth (App Gateway Route Table)
module "fw_ha_management_route_association" {
  source = "../../../../module/azure/route-table-association"
  
  subnet_id      = module.nprod_firewall_ha_management_subnet.subnet_id
  route_table_id = module.nprod_hub_rt.route_table_id
}

