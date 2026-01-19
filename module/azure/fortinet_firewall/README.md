# Azure Fortinet Firewall Module

This Terraform module creates a highly available Fortinet FortiGate firewall deployment on Azure with load balancing and comprehensive security features.

## Features

- **High Availability**: Active-passive or active-active deployment modes
- **Load Balancing**: Internal and external load balancer support
- **Marketplace Integration**: Support for BYOL and pay-as-you-go licensing
- **Network Security**: Multiple network interfaces for external, internal, and HA traffic
- **Availability Zones**: Zone-redundant deployment for high availability
- **FortiManager Integration**: Centralized management and monitoring
- **Accelerated Networking**: Enhanced network performance
- **Boot Diagnostics**: Comprehensive VM diagnostics and monitoring

## Usage

```hcl
module "fortinet_firewall" {
  source = "../../module/azure/fortinet_firewall"

  # Basic Configuration
  name_prefix         = "fgt"
  resource_group_name = "rg-example"
  location           = "East US"
  instance_count     = 2

  # Network Configuration
  external_subnet_id = azurerm_subnet.external.id
  internal_subnet_id = azurerm_subnet.internal.id
  ha_subnet_id       = azurerm_subnet.ha.id
  ha_management_subnet_id = azurerm_subnet.ha_mgmt.id

  # IP Configuration
  external_private_ips = ["10.0.1.10", "10.0.1.11"]
  internal_private_ips = ["10.0.2.10", "10.0.2.11"]
  ha_private_ips       = ["10.0.3.10", "10.0.3.11"]

  # Load Balancer Configuration
  enable_lb_public_ip = true
  internal_lb_frontend_ip = "10.0.2.100"

  # FortiGate Configuration
  admin_username = "admin"
  admin_password = "SecurePassword123!"
  vm_size       = "Standard_F4s"

  # High Availability
  ha_mode = "active-passive"
  primary_firewall_index = 0

  # Marketplace Configuration
  image_sku = "fortinet_fg-vm_byol"
  image_version = "7.6.3"
  use_byol = true

  # FortiManager Integration
  connect_to_fortimanager = true
  forti_manager_ip = "10.0.4.10"

  # Load Balancer Ports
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
      name         = "ssh"
      frontend_port = 22
      backend_port  = 22
      protocol      = "Tcp"
    }
  ]

  tags = {
    Environment = "Production"
    Purpose     = "Network Security"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| name_prefix | Prefix for resource names | string | yes |
| resource_group_name | Resource group name | string | yes |
| location | Azure region | string | yes |
| external_subnet_id | External subnet ID | string | yes |
| internal_subnet_id | Internal subnet ID | string | yes |
| ha_subnet_id | HA subnet ID | string | yes |
| ha_management_subnet_id | HA Management subnet ID (mandatory for Azure Portal deployment) | string | yes |
| external_private_ips | External private IP addresses | list(string) | yes |
| internal_private_ips | Internal private IP addresses | list(string) | yes |
| ha_private_ips | HA private IP addresses | list(string) | yes |
| admin_password | Admin password | string | yes |
| instance_count | Number of firewall instances | number | no |
| internal_lb_frontend_ip | Internal load balancer frontend IP address | string | no |
| enable_management_public_ips | Enable management public IPs for FortiGate instances | bool | no |
| enable_lb_public_ip | Enable public IP for Load Balancer (set to false for internal LB) | bool | no |
| vm_size | VM size for firewalls | string | no |
| admin_username | Admin username | string | no |
| tags | Tags to apply | map(string) | no |
| vm_instance_architecture | VM instance architecture (X64 - Intel/AMD based processor) | string | no |
| vm_generation | VM generation (Gen1 for FortiGate 6.4-7.4) | string | no |
| fortigate_name_prefix | FortiGate name prefix | string | no |
| image_sku | Image SKU - BYOL or FortiFlex | string | no |
| image_version | Image version (e.g., 7.6.3) | string | no |
| size_2x_standard_f4s | Use 2x Standard F4s VMs | bool | no |
| marketplace_offer | Fortinet marketplace offer to use | string | no |
| use_byol | Use BYOL licensing instead of pay-as-you-go | bool | no |
| custom_plan_name | Custom plan name (overrides default BYOL/PAYG selection) | string | no |
| custom_plan_product | Custom plan product (overrides default marketplace offer) | string | no |
| custom_plan_publisher | Custom plan publisher (overrides default 'fortinet') | string | no |
| enable_availability_zones | Enable availability zones for high availability | bool | no |
| availability_zones | List of availability zones for the firewalls | list(string) | no |
| accelerated_networking | Enable accelerated networking | bool | no |
| enable_external_public_ips | Enable public IPs for FortiGate external interfaces | bool | no |
| external_lb_public_ip | External load balancer public IP | string | no |
| fortigate_a_management_public_ip | FortiGate A management public IP | string | no |
| fortigate_b_management_public_ip | FortiGate B management public IP | string | no |
| connect_to_fortimanager | Connect to FortiManager | bool | no |
| forti_manager_ip | FortiManager IP address (optional) | string | no |
| forti_manager_serial | FortiManager serial number (optional) | string | no |
| serial_console | Enable serial console access | bool | no |
| forti_gate_session_sync | Enable FortiGate session synchronization | bool | no |
| forti_gate_probe_response | Enable FortiGate probe response | bool | no |
| lb_ports | List of ports to configure on the load balancer | list(object) | no |
| lb_health_probe_port | Port for load balancer health probe | number | no |
| lb_health_probe_protocol | Protocol for load balancer health probe | string | no |
| lb_health_probe_interval | Interval in seconds for load balancer health probe | number | no |
| lb_health_probe_timeout | Timeout in seconds for load balancer health probe | number | no |
| lb_health_probe_unhealthy_threshold | Number of failed probes before marking unhealthy | number | no |
| ha_mode | High Availability mode: 'active-active' or 'active-passive' | string | no |
| primary_firewall_index | Index of the primary firewall (0 or 1) for active-passive mode | number | no |
| enable_boot_diagnostics | Enable boot diagnostics for the VMs | bool | no |
| boot_diagnostics_storage_account | Storage account for boot diagnostics (empty for managed storage) | string | no |
| enable_system_assigned_identity | Enable system assigned managed identity for the VMs | bool | no |
| key_vault_id | ID of the Key Vault for storing secrets and certificates | string | no |
| key_vault_name | Name of the Key Vault for storing secrets and certificates | string | no |

## Outputs

| Name | Description |
|------|-------------|
| firewall_vm_ids | IDs of the FortiGate VMs |
| external_lb_id | ID of the external load balancer |
| internal_lb_id | ID of the internal load balancer |
| external_lb_public_ip | Public IP of the external load balancer |
| internal_lb_private_ip | Private IP of the internal load balancer |
| management_public_ips | Management public IPs of the FortiGate VMs |

## Examples

### Basic FortiGate Deployment

```hcl
module "basic_fortigate" {
  source = "../../module/azure/fortinet_firewall"

  name_prefix         = "fgt-basic"
  resource_group_name = "rg-example"
  location           = "East US"

  external_subnet_id = azurerm_subnet.external.id
  internal_subnet_id = azurerm_subnet.internal.id
  ha_subnet_id       = azurerm_subnet.ha.id
  ha_management_subnet_id = azurerm_subnet.ha_mgmt.id

  external_private_ips = ["10.0.1.10", "10.0.1.11"]
  internal_private_ips = ["10.0.2.10", "10.0.2.11"]
  ha_private_ips       = ["10.0.3.10", "10.0.3.11"]

  admin_password = "SecurePassword123!"
}
```

### High Availability FortiGate

```hcl
module "ha_fortigate" {
  source = "../../module/azure/fortinet_firewall"

  name_prefix         = "fgt-ha"
  resource_group_name = "rg-example"
  location           = "East US"
  instance_count     = 2

  external_subnet_id = azurerm_subnet.external.id
  internal_subnet_id = azurerm_subnet.internal.id
  ha_subnet_id       = azurerm_subnet.ha.id
  ha_management_subnet_id = azurerm_subnet.ha_mgmt.id

  external_private_ips = ["10.0.1.10", "10.0.1.11"]
  internal_private_ips = ["10.0.2.10", "10.0.2.11"]
  ha_private_ips       = ["10.0.3.10", "10.0.3.11"]

  admin_password = "SecurePassword123!"

  ha_mode = "active-passive"
  primary_firewall_index = 0

  enable_availability_zones = true
  availability_zones = ["1", "2"]
}
```

### FortiGate with FortiManager

```hcl
module "fortigate_with_fortimanager" {
  source = "../../module/azure/fortinet_firewall"

  name_prefix         = "fgt-mgmt"
  resource_group_name = "rg-example"
  location           = "East US"

  external_subnet_id = azurerm_subnet.external.id
  internal_subnet_id = azurerm_subnet.internal.id
  ha_subnet_id       = azurerm_subnet.ha.id
  ha_management_subnet_id = azurerm_subnet.ha_mgmt.id

  external_private_ips = ["10.0.1.10", "10.0.1.11"]
  internal_private_ips = ["10.0.2.10", "10.0.2.11"]
  ha_private_ips       = ["10.0.3.10", "10.0.3.11"]

  admin_password = "SecurePassword123!"

  connect_to_fortimanager = true
  forti_manager_ip = "10.0.4.10"
  forti_manager_serial = "FGVM000000000000"
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- The module supports both BYOL and pay-as-you-go licensing models
- High availability requires at least 2 firewall instances
- Availability zones provide fault tolerance and high availability
- FortiManager integration enables centralized management and monitoring
- Load balancer configuration supports both internal and external traffic
- Accelerated networking enhances network performance for high-throughput scenarios
