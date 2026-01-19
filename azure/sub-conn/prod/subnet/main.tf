locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# Reference existing Production VNet
data "azurerm_virtual_network" "prod_vnet" {
  name                = "vnet-prod"
  resource_group_name = "rg-prod"
}

# Route Table for FortiGate Internal Routing
module "prod_fw_int_rt" {
  source = "../../../../module/azure/route-table"

  route_table_name    = "prod-fw-int-rt"
  location            = "UAE North"
  resource_group_name = "rg-prod"

  routes = [
    {
      name                   = "internet-to-fortigate"
      address_prefix         = "0.0.0.0/0"
      next_hop_type          = "VirtualAppliance"
      next_hop_in_ip_address = "10.200.9.120" # FortiGate Internal LB IP
    }
  ]

  tags = merge(local.tags, { Purpose = "fortigate-routing" })
}

# ======================
# Subnets Configuration
# ======================

module "prod_loadbalancer_subnet" {
  source              = "../../../../module/azure/subnet"
  subnet_name         = "sub-loadbalancer"
  resource_group_name = "rg-prod"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  address_prefixes    = ["10.200.8.0/25"]
}

module "prod_external_firewall_subnet" {
  source              = "../../../../module/azure/subnet"
  subnet_name         = "sub-fw-ext"
  resource_group_name = "rg-prod"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  address_prefixes    = ["10.200.8.128/25"]
}

module "prod_internal_firewall_subnet" {
  source              = "../../../../module/azure/subnet"
  subnet_name         = "sub-fw-int"
  resource_group_name = "rg-prod"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  address_prefixes    = ["10.200.9.0/25"]
}

module "prod_firewall_ha_sync_subnet" {
  source              = "../../../../module/azure/subnet"
  subnet_name         = "sub-fw-ha-sync"
  resource_group_name = "rg-prod"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  address_prefixes    = ["10.200.9.128/25"]
}

module "prod_app_gateway_subnet" {
  source              = "../../../../module/azure/subnet"
  subnet_name         = "sub-app-gw"
  resource_group_name = "rg-prod"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  address_prefixes    = ["10.200.10.0/24"]
}

module "prod_iaas_subnet" {
  source              = "../../../../module/azure/subnet"
  subnet_name         = "sub-iaas"
  resource_group_name = "rg-prod"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  address_prefixes    = ["10.200.11.0/24"]
}

module "prod_firewall_ha_management_subnet" {
  source              = "../../../../module/azure/subnet"
  subnet_name         = "sub-fw-ha-management"
  resource_group_name = "rg-prod"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  address_prefixes    = ["10.200.12.0/25"]
}

module "prod_protected_A_subnet" {
  source              = "../../../../module/azure/subnet"
  subnet_name         = "sub-protected-A"
  resource_group_name = "rg-prod"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  address_prefixes    = ["10.200.12.128/25"]
}

# ============================
# Route Table Associations
# ============================

module "iaas_route_association" {
  source          = "../../../../module/azure/route-table-association"
  subnet_id       = module.prod_iaas_subnet.subnet_id
  route_table_id  = module.prod_fw_int_rt.route_table_id
}