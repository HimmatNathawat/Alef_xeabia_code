# Data source to reference the existing VNet
data "azurerm_virtual_network" "itops_conn_nprod_vnet" {
  name                = "vnet-conn-itops-nprod"
  resource_group_name = "rg-conn-itops-nprod"
}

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
}

# Firewall (External) subnet - 10.213.8.0/25 (256 IPs, 251 usable)
module "itops_conn_nprod_firewall_external_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-fw-ext"
  resource_group_name   = "rg-conn-itops-nprod"
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_nprod_vnet.name
  address_prefixes      = ["10.213.8.0/25"]
}

# Firewall (Internal) subnet - 10.213.8.128/25 (256 IPs, 251 usable)
module "itops_conn_nprod_firewall_internal_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-fw-int"
  resource_group_name   = "rg-conn-itops-nprod"
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_nprod_vnet.name
  address_prefixes      = ["10.213.8.128/25"]
}

# App Gateway subnet - 10.213.9.0/24 (256 IPs, 251 usable)
module "itops_conn_nprod_app_gateway_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-app-gw"
  resource_group_name   = "rg-conn-itops-nprod"
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_nprod_vnet.name
  address_prefixes      = ["10.213.9.0/24"]
}

# Load Balancer subnet - 10.213.10.0/24 (256 IPs, 251 usable)
module "itops_conn_nprod_load_balancer_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-loadbalancer"
  resource_group_name   = "rg-conn-itops-nprod"
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_nprod_vnet.name
  address_prefixes      = ["10.213.10.0/24"]
}

# HA Sync subnet - 10.213.11.0/25 (128 IPs, 123 usable)
module "itops_conn_nprod_ha_sync_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-ha-sync"
  resource_group_name   = "rg-conn-itops-nprod"
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_nprod_vnet.name
  address_prefixes      = ["10.213.11.0/25"]
}

# HA Management subnet - 10.213.11.128/25 (128 IPs, 123 usable)
module "itops_conn_nprod_ha_management_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-ha-management"
  resource_group_name   = "rg-conn-itops-nprod"
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_nprod_vnet.name
  address_prefixes      = ["10.213.11.128/25"]
}

# Protected A subnet - 10.213.12.0/25 (128 IPs, 123 usable)
module "itops_conn_nprod_protected_a_subnet" {
  source = "../../../../module/azure/subnet"
  
  subnet_name           = "subnet-protected-a"
  resource_group_name   = "rg-conn-itops-nprod"
  virtual_network_name  = data.azurerm_virtual_network.itops_conn_nprod_vnet.name
  address_prefixes      = ["10.213.12.0/25"]
}

