# Windows Virtual Machine Module

This module creates one or more Azure Windows Virtual Machines with network security groups, public IP addresses, and optional Key Vault integration for credential management.

## Files

### `main.tf`

Contains the main resource definitions:

- **Locals**: Configures VM names, admin password source (Key Vault or direct), and common tags
- **Data sources**: Fetches admin password from Key Vault if configured, fetches current client config
- **azurerm_network_security_group**: Creates NSGs for each VM (optional)
- **azurerm_network_security_rule**: Creates security rules for each NSG
- **azurerm_public_ip**: Creates public IP addresses for VMs
- **azurerm_network_interface**: Creates network interfaces for VMs
- **azurerm_windows_virtual_machine**: Creates Windows virtual machines
- **azurerm_virtual_machine_extension**: Creates VM extensions if specified

Key features:

- Supports multiple Windows VMs from a single module call
- Optional Key Vault integration for secure credential management
- Automatic NSG creation with customizable security rules
- Public IP assignment option
- Flexible disk configuration
- VM extensions support

## Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| `resource_group_name` | Resource group name | string | yes |
| `location` | Azure region | string | yes |
| `subnet_id` | Subnet ID for network interfaces | string | yes |
| `vms` | Map of Windows VM configurations | map(object) | yes |
| `enable_nsg` | Whether to create NSGs | bool | yes |
| `nsg_rules` | Security rules for NSGs | list(object) | yes |
| `enable_diagnostics` | Enable diagnostic settings | bool | yes |
| `log_analytics_workspace_id` | Log Analytics workspace ID | string | yes |
| `use_key_vault_credentials` | Use Key Vault for admin credentials | bool | yes |
| `key_vault_id` | Key Vault ID | string | yes |
| `admin_password_secret_name` | Secret name in Key Vault for admin password | string | yes |
| `admin_user` | Admin username | string | yes |
| `admin_pass` | Admin password (if not using Key Vault) | string | yes |
| `enable_backup` | Enable Azure Backup for VMs | bool | yes |
| `backup_vault_name` | Backup vault name | string | yes |
| `backup_policy_id` | Backup policy ID | string | yes |
| `enable_boot_diagnostics` | Enable boot diagnostics | bool | yes |
| `boot_diagnostics_storage_account` | Storage account URI for boot diagnostics | string | yes |
| `enable_sentinelone` | Enable SentinelOne extension globally | bool | yes |
| `pip_allocation_method` | Public IP allocation method | string | no (default: "Static") |
| `pip_sku` | Public IP SKU | string | no (default: "Standard") |
| `private_ip_address_allocation` | NIC private IP allocation | string | no (default: "Dynamic") |
| `sentinelone_extension_name` | Name of the SentinelOne VM Extension | string | no (default: "WindowsExtension") |
| `sentinelone_publisher` | Publisher for SentinelOne Extension | string | no (default: "SentinelOne.WindowsExtension") |
| `sentinelone_type` | Type of SentinelOne extension | string | no (default: "WindowsExtension") |
| `sentinelone_type_handler_version` | Version of SentinelOne Extension Handler | string | no (default: "1.4") |
| `sentinelone_auto_upgrade_minor_version` | Auto-upgrade minor versions | bool | no (default: false) |
| `sentinelone_timeout_create` | Timeout for creating SentinelOne extension | string | no (default: "60m") |
| `sentinelone_timeout_delete` | Timeout for deleting SentinelOne extension | string | no (default: "120m") |
| `sentinelone_provision_command` | Local command after SentinelOne installation | string | no (default: "echo 'SentinelOne Installed'") |
| `sentinelone_site_token` | Site token for SentinelOne deployment | string | yes |
| `sentinelone_console_api_token` | Console API key for SentinelOne | string | yes |
| `sentinelone_agent_version` | Windows agent version of SentinelOne | string | no (default: "23.2.3.358") |
| `tags` | Tags to apply | map(string) | yes |

### `variables.tf`

Defines comprehensive input variables for:

- **vms**: Map of VM configurations (multiple VMs supported)
- **resource_group_name**: Resource group name
- **location**: Azure region
- **network_security_group_id**: Existing NSG ID (optional)
- **public_ip_address**: List of public IP objects
- **subnet_id**: Subnet ID for network interfaces
- **admin_username**: Admin username for VMs
- **admin_password**: Admin password (if not using Key Vault)
- **use_key_vault_credentials**: Whether to use Key Vault for credentials
- **admin_password_secret_name**: Secret name in Key Vault
- **key_vault_id**: Key Vault ID
- **enable_nsg**: Whether to create NSGs
- **nsg_rules**: Security rules for NSGs
- **tags**: Tags to apply

Additional variables for VM configuration, disks, extensions, Windows licenses, etc.

### `outputs.tf`

Exports the following values:

- **vm_ids**: IDs of all created VMs
- **vm_names**: Names of all created VMs
- **vm_public_ips**: Public IP addresses of VMs
- **vm_private_ips**: Private IP addresses of VMs
- **network_interface_ids**: IDs of network interfaces
- **network_security_group_ids**: IDs of NSGs created
