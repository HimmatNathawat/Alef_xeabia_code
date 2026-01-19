# Azure Key Vault Module

This Terraform module creates an Azure Key Vault with comprehensive security features, network access controls, and access policies.

## Features

- **Security**: Soft delete, purge protection, and disk encryption support
- **Access Control**: Both RBAC and traditional access policies
- **Network Security**: Configurable network ACLs with IP rules and subnet restrictions
- **Monitoring**: Optional diagnostic settings for Azure Monitor integration
- **Private Endpoint**: Optional private endpoint configuration
- **Flexible SKU**: Support for both standard and premium tiers

## Usage

```hcl
module "key_vault" {
  source = "../../module/azure/keyvault"

  # Basic Configuration
  name                = "kv-example"
  location            = "East US"
  resource_group_name = "rg-example"
  sku_name           = "standard"

  # Security Configuration
  enabled_for_disk_encryption = true
  soft_delete_retention_days  = 7
  purge_protection_enabled    = false

  # Access Control
  enable_rbac_authorization = true
  assign_admin_role        = true
  admin_principal_id       = data.azurerm_client_config.current.object_id

  # Network Configuration
  network_acls = {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    ip_rules                   = ["203.0.113.0/24"]
    virtual_network_subnet_ids = [azurerm_subnet.example.id]
  }

  # Private Endpoint
  enable_private_endpoint     = true
  private_endpoint_subnet_id = azurerm_subnet.private.id
  private_dns_zone_ids       = [azurerm_private_dns_zone.example.id]

  # Monitoring
  enable_diagnostic_settings = true
  log_analytics_workspace_id = "/subscriptions/.../workspaces/example"

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| name | Name of the Key Vault | string | yes |
| location | Azure region for the Key Vault | string | yes |
| resource_group_name | Resource group name for the Key Vault | string | yes |
| enabled_for_disk_encryption | Enable Key Vault for disk encryption | bool | no |
| soft_delete_retention_days | Number of days to retain deleted secrets | number | no |
| purge_protection_enabled | Enable purge protection | bool | no |
| sku_name | SKU name for the Key Vault (standard or premium) | string | no |
| network_acls | Network access control list configuration | object | no |
| enable_rbac_authorization | Enable RBAC authorization instead of access policies | bool | no |
| access_policies | Access policies for the Key Vault (used when RBAC is disabled) | list(object) | no |
| enable_diagnostic_settings | Enable diagnostic settings for Key Vault | bool | no |
| log_analytics_workspace_id | Log Analytics workspace ID for diagnostics | string | no |
| tags | Tags to apply to the Key Vault | map(string) | no |
| enable_private_endpoint | Enable private endpoint for Key Vault | bool | no |
| private_endpoint_subnet_id | Subnet ID for the private endpoint | string | no |
| private_dns_zone_ids | List of private DNS zone IDs for Key Vault | list(string) | no |
| assign_admin_role | Whether to assign Key Vault Administrator role to the specified principal | bool | no |
| admin_principal_id | The principal ID to assign Key Vault Administrator role to | string | no |

## Outputs

| Name | Description |
|------|-------------|
| key_vault_id | The ID of the Key Vault |
| key_vault_uri | The URI of the Key Vault |
| key_vault_name | The name of the Key Vault |
| key_vault_resource_id | The resource ID |

## Examples

### Basic Key Vault

```hcl
module "basic_key_vault" {
  source = "../../module/azure/keyvault"

  name                = "kv-basic"
  location            = "East US"
  resource_group_name = "rg-example"
  sku_name           = "standard"
}
```

### Key Vault with Network Restrictions

```hcl
module "restricted_key_vault" {
  source = "../../module/azure/keyvault"

  name                = "kv-restricted"
  location            = "East US"
  resource_group_name = "rg-example"
  sku_name           = "premium"

  network_acls = {
    default_action             = "Deny"
    bypass                     = "AzureServices"
    ip_rules                   = ["203.0.113.0/24", "198.51.100.0/24"]
    virtual_network_subnet_ids = [azurerm_subnet.example.id]
  }

  enable_rbac_authorization = true
}
```

### Key Vault with Private Endpoint

```hcl
module "private_key_vault" {
  source = "../../module/azure/keyvault"

  name                = "kv-private"
  location            = "East US"
  resource_group_name = "rg-example"
  sku_name           = "premium"

  enable_private_endpoint     = true
  private_endpoint_subnet_id = azurerm_subnet.private.id
  private_dns_zone_ids       = [azurerm_private_dns_zone.example.id]

  enable_rbac_authorization = true
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- The module supports both RBAC and traditional access policies
- Network ACLs provide fine-grained access control
- Soft delete and purge protection enhance data safety
- Private endpoints provide additional network isolation
- Diagnostic settings enable comprehensive monitoring and logging
