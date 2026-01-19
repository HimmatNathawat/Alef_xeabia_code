# Azure VM Module

This Terraform module creates and manages Azure Virtual Machines with comprehensive security, monitoring, and management features.

## Features

- **Multi-VM Support**: Create multiple VMs with individual configurations
- **Security**: Network Security Groups (NSG) with customizable rules
- **Monitoring**: Azure Monitor diagnostics and Log Analytics integration
- **Endpoint Protection**: Optional SentinelOne agent deployment
- **Flexible Images**: Support for marketplace images, custom images, and compute gallery images
- **Backup**: Optional Azure Backup integration
- **Individual Control**: Per-VM configuration for extensions and features

## Usage

```hcl
module "linux_vms" {
  source = "../../../module/azure/vm"

  # Basic Configuration
  resource_group_name = "rg-example"
  location           = "East US"
  admin_user         = "azureuser"
  admin_password     = "SecurePassword123!"

  # VM Configurations
  vms = {
    "web-server" = {
      size       = "Standard_D2s_v5"
      disk_size  = 128
      enable_sentinelone = true
      source_image_reference = {
        publisher = "Canonical"
        offer     = "0001-com-ubuntu-server-focal"
        sku       = "20_04-lts"
        version   = "latest"
      }
    }
    "pentest-vm" = {
      size       = "Standard_D4s_v5"
      disk_size  = 128
      enable_sentinelone = false  # Disable for penetration testing
      source_image_reference = {
        publisher = "kali-linux"
        offer     = "kali"
        sku       = "kali-2025-2"
        version   = "latest"
      }
      image_plan = {
        publisher = "kali-linux"
        product   = "kali"
        name      = "kali-2025-2"
      }
    }
  }

  # Security Configuration
  enable_nsg = true
  nsg_rules = [
    {
      name                       = "SSH"
      priority                   = 1001
      direction                  = "Inbound"
      access                    = "Allow"
      protocol                  = "Tcp"
      source_port_range         = "*"
      destination_port_range    = "22"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  ]

  # Monitoring Configuration
  enable_diagnostics = true
  log_analytics_workspace_id = "/subscriptions/.../workspaces/example"

  # SentinelOne Configuration
  enable_sentinelone = true
  sentinelone_site_token = "your-site-token"
  sentinelone_console_api_token = "your-console-api-token"
  sentinelone_type_handler_version = "1.0"
  sentinelone_agent_version = "25.2.2.14"
}
```

## SentinelOne Configuration

### Overview
SentinelOne provides endpoint detection and response (EDR) capabilities for Linux VMs. The module supports per-VM control of SentinelOne deployment.

### Configuration Options

#### Global SentinelOne Settings
- `enable_sentinelone`: Enable/disable SentinelOne for all VMs (default: `false`)
- `sentinelone_site_token`: Site token from SentinelOne console (sensitive)
- `sentinelone_console_api_token`: Console API token from SentinelOne console (sensitive)
- `sentinelone_type_handler_version`: Extension type handler version (default: `"1.0"`)
- `sentinelone_agent_version`: Agent version to install (default: `"25.2.2.14"`)

#### Per-VM SentinelOne Control
Each VM can individually control SentinelOne deployment:

```hcl
vms = {
  "secure-server" = {
    enable_sentinelone = true   # This VM gets SentinelOne
    # ... other config
  }
  "pentest-vm" = {
    enable_sentinelone = false  # This VM is excluded from SentinelOne
    # ... other config
  }
}
```

### SentinelOne Extension Details

The module creates a `SentinelOneLinuxExtension` with the following configuration:

- **Publisher**: `SentinelOne.LinuxExtension`
- **Type**: `LinuxExtension`
- **Settings**: Agent version and site token (public)
- **Protected Settings**: Console API token (encrypted)
- **Auto Upgrade**: Minor version updates are automatically applied
- **Lifecycle**: Extension uses `create_before_destroy` to minimize downtime

### Security Considerations

1. **Sensitive Data**: Site and console API tokens are stored in `protected_settings` and encrypted
2. **Per-VM Control**: Individual VMs can be excluded from SentinelOne (useful for pentesting VMs)
3. **Key Vault Integration**: Tokens should be stored in Azure Key Vault for production use

### Troubleshooting

#### Common Issues

1. **Encryption Certificate Error**
   - Ensure tokens are properly stored in Key Vault
   - Verify VM has access to Key Vault secrets
   - Check that tokens are valid and not expired

2. **Extension Installation Failure**
   - Verify network connectivity from VM to SentinelOne services
   - Check that the agent version is valid
   - Ensure the VM has sufficient resources

3. **Token Issues**
   - Verify tokens are correctly retrieved from Key Vault
   - Check token permissions in SentinelOne console
   - Ensure tokens are not expired

4. **Extension Update Issues**
   - The extension may show as "updating in-place" during configuration changes
   - This is normal behavior when updating settings or protected_settings
   - The `create_before_destroy` lifecycle rule minimizes downtime
   - Monitor the extension status in Azure Portal during updates

## Variables

### Required Variables

| Name | Description | Type |
|------|-------------|------|
| `resource_group_name` | Name of the resource group | `string` |
| `location` | Azure region for resources | `string` |
| `vms` | Map of VM configurations | `map(object)` |

### Optional Variables

| Name | Description | Type | Default |
|------|-------------|------|---------|
| `admin_user` | Admin username for VMs | `string` | `"azureuser"` |
| `admin_password` | Admin password for VMs | `string` | `null` |
| `enable_nsg` | Enable NSG for VMs | `bool` | `true` |
| `enable_diagnostics` | Enable diagnostics for VMs | `bool` | `false` |
| `enable_sentinelone` | Enable SentinelOne for VMs | `bool` | `false` |
| `sentinelone_type_handler_version` | SentinelOne extension version | `string` | `"1.0"` |
| `sentinelone_agent_version` | SentinelOne agent version | `string` | `"25.2.2.14"` |

## Outputs

| Name | Description |
|------|-------------|
| `vm_ids` | Map of VM IDs |
| `vm_public_ips` | Map of VM public IP addresses |
| `vm_private_ips` | Map of VM private IP addresses |
| `nsg_ids` | Map of NSG IDs |
| `sentinelone_extension_ids` | Map of SentinelOne extension IDs |

## Examples

### Basic Ubuntu VM
```hcl
vms = {
  "web-server" = {
    size       = "Standard_D2s_v5"
    disk_size  = 128
  }
}
```

### Kali Linux VM for Penetration Testing
```hcl
vms = {
  "pentest-vm" = {
    size       = "Standard_D4s_v5"
    disk_size  = 128
    enable_sentinelone = false  # Exclude from security monitoring
    source_image_reference = {
      publisher = "kali-linux"
      offer     = "kali"
      sku       = "kali-2025-2"
      version   = "latest"
    }
    image_plan = {
      publisher = "kali-linux"
      product   = "kali"
      name      = "kali-2025-2"
    }
  }
}
```

### VM with Custom Image
```hcl
vms = {
  "custom-vm" = {
    size       = "Standard_D2s_v5"
    disk_size  = 128
    custom_image_id = "/subscriptions/.../images/custom-image"
  }
}
```

### VM with Compute Gallery Image
```hcl
vms = {
  "gallery-vm" = {
    size       = "Standard_D2s_v5"
    disk_size  = 128
    compute_gallery_image = {
      gallery_name = "ImgGallery"
      image_name   = "Img-Ubuntu_CIShardened"
      version      = "0.0.1"
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

