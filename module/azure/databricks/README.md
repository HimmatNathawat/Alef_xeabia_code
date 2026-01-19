# Azure Databricks Workspace Module

This Terraform module creates an Azure Databricks workspace with optional VNet injection and comprehensive diagnostic settings.

## Features

- **VNet Injection**: Secure networking with public and private subnets
- **SKU Options**: Standard and Premium tiers
- **Network Security**: NSG rules and public network access control
- **Managed Resources**: Automatic managed resource group management
- **Comprehensive Monitoring**: Extensive diagnostic settings for all Databricks components
- **Private Connectivity**: Support for private endpoints and secure networking
- **No Public IP**: Option to disable public IP for clusters

## Usage

```hcl
module "databricks_workspace" {
  source = "../../module/azure/databricks"

  # Basic Configuration
  databricks_workspace_name = "databricks-example"
  resource_group_name       = "rg-example"
  location                 = "East US"
  sku                     = "premium"

  # Network Configuration
  public_network_access_enabled = false
  network_security_group_rules_required = true

  # VNet Injection
  vnet_id             = azurerm_virtual_network.example.id
  private_subnet_name = "subnet-databricks-private"
  public_subnet_name  = "subnet-databricks-public"
  private_nsg_assoc_id = azurerm_subnet_network_security_group_association.private.id
  public_nsg_assoc_id  = azurerm_subnet_network_security_group_association.public.id

  # Cluster Configuration
  no_public_ip = true

  # Managed Resource Group
  managed_resource_group_name = "rg-databricks-managed"

  # Monitoring
  log_analytics_workspace_id = "/subscriptions/.../workspaces/example"

  tags = {
    Environment = "Production"
    Purpose     = "Analytics"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| databricks_workspace_name | Name of the workspace | string | yes |
| resource_group_name | Resource group name | string | yes |
| location | Azure region | string | yes |
| sku | SKU (standard or premium) | string | no |
| public_network_access_enabled | Enable public network access | bool | no |
| network_security_group_rules_required | Require NSG rules | bool | no |
| managed_resource_group_name | Managed resource group name | string | no |
| no_public_ip | Disable public IP for clusters | bool | no |
| vnet_id | Virtual network ID | string | no |
| private_subnet_name | Private subnet name | string | no |
| public_subnet_name | Public subnet name | string | no |
| private_nsg_assoc_id | Private subnet NSG association ID | string | no |
| public_nsg_assoc_id | Public subnet NSG association ID | string | no |
| log_analytics_workspace_id | Log Analytics workspace ID | string | no |
| tags | Tags to apply | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| databricks_workspace_id | The ID of the workspace |
| databricks_workspace_url | The URL of the workspace |
| workspace_storage_identity | Storage identity |
| managed_resource_group_id | Managed resource group ID |

## Examples

### Basic Databricks Workspace

```hcl
module "basic_databricks" {
  source = "../../module/azure/databricks"

  databricks_workspace_name = "databricks-basic"
  resource_group_name       = "rg-example"
  location                 = "East US"
  sku                     = "standard"
}
```

### Databricks with VNet Injection

```hcl
module "vnet_databricks" {
  source = "../../module/azure/databricks"

  databricks_workspace_name = "databricks-vnet"
  resource_group_name       = "rg-example"
  location                 = "East US"
  sku                     = "premium"

  public_network_access_enabled = false
  network_security_group_rules_required = true

  vnet_id             = azurerm_virtual_network.example.id
  private_subnet_name = "subnet-databricks-private"
  public_subnet_name  = "subnet-databricks-public"
  no_public_ip        = true
}
```

### Databricks with Monitoring

```hcl
module "monitored_databricks" {
  source = "../../module/azure/databricks"

  databricks_workspace_name = "databricks-monitored"
  resource_group_name       = "rg-example"
  location                 = "East US"
  sku                     = "premium"

  log_analytics_workspace_id = "/subscriptions/.../workspaces/example"
  managed_resource_group_name = "rg-databricks-managed"
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- VNet injection provides enhanced security and network isolation
- Premium SKU includes advanced features like Unity Catalog
- Managed resource groups are automatically created and managed by Azure
- Comprehensive diagnostic settings enable detailed monitoring and logging
- Private connectivity options support enterprise security requirements
