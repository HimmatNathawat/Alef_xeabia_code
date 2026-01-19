locals {
  tags = {
    Purpose     = "subnet-itops-prod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# Data source to reference the existing VNet
data "azurerm_virtual_network" "itops_conn_prod_vnet" {
  name                = "vnet-conn-itops-prod"
  resource_group_name = "rg-conn-itops-prod"
}

# Firewall External Subnet
module "sub_fw_ext" {
  source = "../../../../module/azure/subnet"

  subnet_name           = "subnet-fw-ext"
  resource_group_name   = data.azurerm_virtual_network.itops_conn_prod_vnet.resource_group_name
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_prod_vnet.name
  address_prefixes      = ["10.213.0.0/25"]
}

# Firewall Internal Subnet
module "sub_fw_int" {
  source = "../../../../module/azure/subnet"

  subnet_name           = "subnet-fw-int"
  resource_group_name   = data.azurerm_virtual_network.itops_conn_prod_vnet.resource_group_name
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_prod_vnet.name
  address_prefixes      = ["10.213.0.128/25"]
}

# App Gateway Subnet
module "sub_app_gw" {
  source = "../../../../module/azure/subnet"

  subnet_name           = "subnet-app-gw"
  resource_group_name   = data.azurerm_virtual_network.itops_conn_prod_vnet.resource_group_name
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_prod_vnet.name
  address_prefixes      = ["10.213.1.0/24"]
}

# Load Balancer Subnet
module "sub_loadbalancer" {
  source = "../../../../module/azure/subnet"

  subnet_name           = "subnet-loadbalancer"
  resource_group_name   = data.azurerm_virtual_network.itops_conn_prod_vnet.resource_group_name
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_prod_vnet.name
  address_prefixes      = ["10.213.2.0/24"]
}

# HA Sync Subnet
module "sub_ha_sync" {
  source = "../../../../module/azure/subnet"

  subnet_name           = "subnet-ha-sync"
  resource_group_name   = data.azurerm_virtual_network.itops_conn_prod_vnet.resource_group_name
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_prod_vnet.name
  address_prefixes      = ["10.213.3.0/25"]
}

# HA Management Subnet
module "sub_ha_management" {
  source = "../../../../module/azure/subnet"

  subnet_name           = "subnet-ha-management"
  resource_group_name   = data.azurerm_virtual_network.itops_conn_prod_vnet.resource_group_name
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_prod_vnet.name
  address_prefixes      = ["10.213.3.128/25"]
}

# Protected A Subnet
module "sub_protected_a" {
  source = "../../../../module/azure/subnet"

  subnet_name           = "subnet-protected-a"
  resource_group_name   = data.azurerm_virtual_network.itops_conn_prod_vnet.resource_group_name
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_prod_vnet.name
  address_prefixes      = ["10.213.4.0/25"]
}
