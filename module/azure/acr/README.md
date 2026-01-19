# Azure Container Registry Module

This Terraform module creates and manages an Azure Container Registry (ACR) with comprehensive security, networking, and management features.

## Features

- **Multiple SKU Support**: Basic, Standard, and Premium tiers
- **Georeplication**: Support for Premium SKU georeplication across regions
- **Network Security**: Configurable public network access and private endpoint support
- **Identity Management**: System-assigned and user-assigned managed identity support
- **Key Vault Integration**: Optional integration for credential management
- **Lifecycle Protection**: Prevents accidental deletion of critical registries

## Usage

```hcl
module "container_registry" {
  source = "../../module/azure/acr"

  # Basic Configuration
  registry_name      = "acr-example"
  resource_group_name = "rg-example"
  location           = "East US"
  sku                = "Premium"

  # Network Configuration
  public_network_access_enabled = false

  # Identity Configuration
  identity_type = "SystemAssigned"

  # Georeplication (Premium SKU only)
  georeplications = [
    {
      location                  = "West US"
      zone_redundancy_enabled  = true
      regional_endpoint_enabled = true
    }
  ]

  # Key Vault Integration
  enable_key_vault_integration = true
  key_vault_id                = "/subscriptions/.../vaults/kv-example"
  key_vault_secret_name       = "acr-admin-password"

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| registry_name | Name of the Azure Container Registry | string | yes |
| resource_group_name | Name of the resource group where the ACR will be created | string | yes |
| location | Azure region where the ACR will be created | string | yes |
| sku | SKU for the Azure Container Registry | string | no |
| admin_enabled | Enable admin user for the ACR | bool | no |
| public_network_access_enabled | Enable public network access for the ACR | bool | no |
| identity_type | Type of identity for the ACR | string | no |
| georeplications | List of georeplications for the ACR (Premium SKU only) | list(object) | no |
| enable_key_vault_integration | Enable Key Vault integration for ACR credential management | bool | no |
| key_vault_id | ID of the Key Vault to integrate with ACR | string | no |
| key_vault_secret_name | Name of the secret in Key Vault for ACR admin password | string | no |
| tags | Tags to apply to the ACR | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| acr_id | The ID of the Azure Container Registry |
| acr_name | The name of the Azure Container Registry |
| acr_login_server | The login server URL of the Azure Container Registry |
| acr_admin_username | The admin username for the Azure Container Registry |
| acr_admin_password | The admin password for the Azure Container Registry (if admin is enabled) |

## Examples

### Basic ACR with Standard SKU

```hcl
module "basic_acr" {
  source = "../../module/azure/acr"

  registry_name      = "acr-basic"
  resource_group_name = "rg-example"
  location           = "East US"
  sku                = "Standard"
  admin_enabled      = true
}
```

### Premium ACR with Georeplication

```hcl
module "premium_acr" {
  source = "../../module/azure/acr"

  registry_name      = "acr-premium"
  resource_group_name = "rg-example"
  location           = "East US"
  sku                = "Premium"

  georeplications = [
    {
      location                  = "West US"
      zone_redundancy_enabled  = true
      regional_endpoint_enabled = true
    },
    {
      location                  = "West Europe"
      zone_redundancy_enabled  = false
      regional_endpoint_enabled = true
    }
  ]
}
```

### ACR with Key Vault Integration

```hcl
module "secure_acr" {
  source = "../../module/azure/acr"

  registry_name      = "acr-secure"
  resource_group_name = "rg-example"
  location           = "East US"
  sku                = "Premium"

  enable_key_vault_integration = true
  key_vault_id                = azurerm_key_vault.example.id
  key_vault_secret_name       = "acr-admin-password"

  public_network_access_enabled = false
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- The module includes lifecycle protection to prevent accidental deletion
- Georeplication is only available with Premium SKU
- Key Vault integration requires appropriate permissions for the ACR identity
- Network access can be controlled through the `public_network_access_enabled` variable
