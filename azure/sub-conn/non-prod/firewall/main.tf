locals {
  tags = {
  Purpose     = "fortigate-firewall"
  Owner       = "operations"
  Build       = "IAC"
  Environment = "Non-Production"
  Data        = "Non-PII"
  CrownJewel  = "Yes"
  BIA         = "High"
  Component   = "firewall"
  Integration = "fortigate-firewall"
}
}
# Data source to reference Global Key Vault
#data "azurerm_key_vault" "global_keyvault" {
#  name                = "kv-nprod-shared"
#  resource_group_name = "global-shared"
#}
 
# Data sources to reference existing subnets
data "azurerm_subnet" "external_subnet" {
  name                 = "sub-fw-ext"
  virtual_network_name = "vnet-nprod"
  resource_group_name  = "rg-nprod"
}
 
data "azurerm_subnet" "internal_subnet" {
  name                 = "sub-fw-int"
  virtual_network_name = "vnet-nprod"
  resource_group_name  = "rg-nprod"
}
 
data "azurerm_subnet" "ha_sync_subnet" {
  name                 = "sub-fw-ha-sync"
  virtual_network_name = "vnet-nprod"
  resource_group_name  = "rg-nprod"
}
 
data "azurerm_subnet" "ha_management_subnet" {
  name                 = "sub-fw-ha-management"
  virtual_network_name = "vnet-nprod"
  resource_group_name  = "rg-nprod"
}

# Data source for storage account for boot diagnostics
data "azurerm_storage_account" "nprodstorage" {
  name                = "nprodstorage"
  resource_group_name = "rg-nprod"
}


# Network Security Groups for Fortinet Firewall Subnets
module "fortinet_external_nsg" {
  source = "../../../../module/azure/nsg"
 
  name                = "nsg-nprod-fw-ext"
  location            = "UAE North"
  resource_group_name = "rg-nprod"
  subnet_id           = data.azurerm_subnet.external_subnet.id
  create_subnet_association = false
 
  security_rules = [
        {
      name                       = "FIrewallVPNVM2"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "4500"
      source_address_prefix      = "*"
      destination_address_prefix = "10.200.0.133"
    },
    {
      name                       = "FIrewallVPNVM3"
      priority                   = 101
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "4500"
      source_address_prefix      = "*"
      destination_address_prefix = "10.200.0.134"
    },
        {
      name                       = "FIrewallVPN2VM2"
      priority                   = 102
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "500"
      source_address_prefix      = "*"
      destination_address_prefix = "10.200.0.133"
    },
    {
      name                       = "FIrewallVPN2VM3"
      priority                   = 103
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "500"
      source_address_prefix      = "*"
      destination_address_prefix = "10.200.0.134"
    },
    {
      name                       = "allow-vpn-ike"
      priority                   = 120
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Udp"
      source_port_range          = "*"
      destination_port_range     = "500"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    {
      name                       = "allow-vpn-nat-t"
      priority                   = 130
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Udp"
      source_port_range          = "*"
      destination_port_range     = "4500"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    # Existing rules in Azure that need to be preserved
    {
      name                       = "FirewallVPNoutboundVM2"
      priority                   = 104
      direction                  = "Outbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "500"
      source_address_prefix      = "10.200.0.133"
      destination_address_prefix = "*"
    },
    {
      name                       = "FirewallVPNoutboundVM3"
      priority                   = 105
      direction                  = "Outbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "500"
      source_address_prefix      = "10.200.0.134"
      destination_address_prefix = "*"
    },
    {
      name                       = "FirewallVPNoutbound2VM2"
      priority                   = 106
      direction                  = "Outbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "4500"
      source_address_prefix      = "10.200.0.133"
      destination_address_prefix = "*"
    },
    {
      name                       = "FirewallVPNoutbound2VM3"
      priority                   = 107
      direction                  = "Outbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "4500"
      source_address_prefix      = "10.200.0.134"
      destination_address_prefix = "*"
    },
    {
      name                       = "HTTP-inbound-outbound"
      priority                   = 140
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    {
      name                       = "icmp"
      priority                   = 131
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Icmp"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    {
      name                       = "icmp-1"
      priority                   = 150
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "Icmp"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  ]
 
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}
 
module "fortinet_internal_nsg" {
  source = "../../../../module/azure/nsg"
 
  name                = "nsg-fw-int"
  location            = "UAE North"
  resource_group_name = "rg-nprod"
  subnet_id           = data.azurerm_subnet.internal_subnet.id
  create_subnet_association = false
 
  security_rules = [
    # Existing rules in Azure that need to be preserved
    {
      name                       = "HTTPS-Any"
      priority                   = 120
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    {
      name                       = "Allow-ssh"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = "14.194.123.58"
      destination_address_prefix = "*"
    },
    {
      name                       = "Allow-ssh-2"
      priority                   = 111
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = "14.140.207.42"
      destination_address_prefix = "*"
    },
    {
      name                       = "HTTPS-443"
      priority                   = 130
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    {
      name                       = "10.205.0.44-RDP"
      priority                   = 140
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "3389"
      source_address_prefix      = "*"
      destination_address_prefix = "10.205.0.44/32"
    },
    {
      name                       = "DNS-Internal"
      priority                   = 142
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "53"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    {
      name                       = "ICMP-internal"
      priority                   = 141
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Icmp"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    {
      name                       = "icmp"
      priority                   = 152
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "Icmp"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  ]
 
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}
 
module "fortinet_ha_management_nsg" {
  source = "../../../../module/azure/nsg"
 
  name                = "nsg-nprod-fw-ha-mgmt"
  location            = "UAE North"
  resource_group_name = "rg-nprod"
  subnet_id           = data.azurerm_subnet.ha_management_subnet.id
  create_subnet_association = true
 
  security_rules = [
    {
      name                       = "HA-Communication"
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    },
    {
      name                       = "allow-ssh-vnet"
      priority                   = 121
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = "10.200.0.0/21"  # VNet only
      destination_address_prefix = "*"
    },
    {
      name                       = "allow-ssh-vnet-2"
      priority                   = 122
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = "10.205.0.0/21"
      destination_address_prefix = "*"
    },
    {
      name                       = "allow-https-vnet"
      priority                   = 110
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "10.200.0.0/21"  # VNet only
      destination_address_prefix = "*"
    },
    # Existing rules in Azure that need to be preserved
    {
      name                       = "HA"
      priority                   = 131
      direction                  = "Outbound"
      access                     = "Allow"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  ]
 
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}
 
# Fortinet Firewall Module
module "nprod_fortinet_firewalls" {
  source = "../../../../module/azure/fortinet_firewall"
 
  name_prefix         = "vm"
  instance_count      = 3
  location            = "UAE North"
  resource_group_name = "rg-nprod"
 
  # Subnet Configuration (4 subnets for Standard_F4s compatibility)
  external_subnet_id = data.azurerm_subnet.external_subnet.id
  internal_subnet_id = data.azurerm_subnet.internal_subnet.id
  ha_subnet_id       = data.azurerm_subnet.ha_sync_subnet.id
  ha_management_subnet_id = data.azurerm_subnet.ha_management_subnet.id
 
  # Private IP Addresses for each subnet
  external_private_ips = ["10.200.0.132", "10.200.0.133", "10.200.0.134"]  # External subnet: 10.200.0.128/25 (avoiding reserved range)
  internal_private_ips = ["10.200.1.4", "10.200.1.5", "10.200.1.6"]    # Internal subnet: 10.200.1.0/25 (avoiding reserved range)
  ha_private_ips       = ["10.200.1.132", "10.200.1.133", "10.200.1.134"]  # HA sync subnet: 10.200.1.128/25 (avoiding reserved range)
  ha_management_private_ips = ["10.200.2.4", "10.200.2.5", "10.200.2.6"]  # HA management subnet: 10.200.2.0/25 - Only [0] has Static, [1] uses Dynamic
 
  # Azure Portal Specific Configuration
  vm_instance_architecture = "X64"
  vm_generation = "Gen1"
  fortigate_name_prefix = "fgt"
  image_sku = "fortinet_fg-vm_byol"
  image_version = "7.4.8"
  size_2x_standard_f4s = true
 
  vm_size         = "Standard_F4s"
  admin_username  = "azureuser"
  admin_password  = "Password1234!"
 
  # Marketplace Configuration
  marketplace_offer = "fortinet_fortigate-vm_v5"
  use_byol = true
  custom_plan_name = "fortinet_fg-vm"
  custom_plan_product = "fortinet_fortigate-vm_v5"
  custom_plan_publisher = "fortinet"
 
  # Availability Zones Configuration
  enable_availability_zones = true
  availability_zones        = ["1", "2", "3"]
 
  # Network Configuration
 
  enable_external_public_ips = false
 
  # Management Public IP Configuration
  enable_management_public_ips = false
 
  # Load Balancer Public IP Configuration
  enable_lb_public_ip = false
 
  # Load Balancer Configuration
  external_lb_public_ip = ""
  internal_lb_frontend_ip = "10.200.1.120"
  fortigate_a_management_public_ip = ""
  fortigate_b_management_public_ip = ""
 
  # FortiGate Advanced Configuration
  forti_gate_session_sync = true
  forti_gate_probe_response = true
  serial_console = true
 
  # FortiManager Configuration
  connect_to_fortimanager = true
  forti_manager_ip = ""
  forti_manager_serial = ""
 
  # Load Balancer Configuration
  lb_ports = [
    {
      name         = "http"
      frontend_port = 80
      backend_port  = 80
      protocol      = "Tcp"
    },
    {
      name         = "https"
      frontend_port = 443
      backend_port  = 443
      protocol      = "Tcp"
    },
    {
      name         = "vpn-ike"
      frontend_port = 500
      backend_port  = 500
      protocol      = "Udp"
    },
    {
      name         = "vpn-nat-t"
      frontend_port = 4500
      backend_port  = 4500
      protocol      = "Udp"
    },
    {
      name         = "udp-10551"
      frontend_port = 10551
      backend_port  = 10551
      protocol      = "Udp"
    }
  ]
  lb_health_probe_port = 8008
  lb_health_probe_protocol = "Tcp"
  lb_health_probe_interval = 5
  lb_health_probe_timeout = 10
  lb_health_probe_unhealthy_threshold = 3
  
  # Enable generic internal LB rule (catch-all)
  create_internal_generic_rule = true
 
  # High Availability Configuration
  ha_mode = "active-active"
  primary_firewall_index = 0
 
  # VM Diagnostics Configuration
  enable_boot_diagnostics = true
  boot_diagnostics_storage_account = data.azurerm_storage_account.nprodstorage.primary_blob_endpoint
  enable_system_assigned_identity = true
 
  # Key Vault Integration
#  key_vault_id = data.azurerm_key_vault.global_keyvault.id
#  key_vault_name = data.azurerm_key_vault.global_keyvault.name
 
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
 
  depends_on = [
    data.azurerm_subnet.external_subnet,
    data.azurerm_subnet.internal_subnet,
    data.azurerm_subnet.ha_sync_subnet,
    data.azurerm_subnet.ha_management_subnet,
    data.azurerm_storage_account.nprodstorage,
  ]
}