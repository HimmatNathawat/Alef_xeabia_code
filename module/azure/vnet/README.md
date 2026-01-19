# Azure Virtual Network Module

This Terraform module creates an Azure Virtual Network (VNet) with optional DDoS protection and diagnostic settings.

## Features

- **DDoS Protection**: Optional DDoS protection with support for creating new plans, using existing plans, or global plans
- **Diagnostic Settings**: Configurable diagnostic settings for monitoring and logging
- **Lifecycle Protection**: Prevents accidental deletion of critical networks
- **Flexible Configuration**: Support for custom address spaces and tagging

## Usage

```hcl
module "virtual_network" {
  source = "../../module/azure/vnet"

  # Basic Configuration
  name                = "vnet-example"
  address_space       = ["10.0.0.0/16"]
  location            = "East US"
  resource_group_name = "rg-example"

  # DDoS Protection
  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = "/subscriptions/.../ddosProtectionPlans/global-ddos-plan"

  # Monitoring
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
| name | The name of the virtual network | string | yes |
| address_space | The address space for the virtual network | list(string) | yes |
| location | The Azure region where the virtual network will be created | string | yes |
| resource_group_name | The name of the resource group where the virtual network will be created | string | yes |
| tags | Tags to apply to the virtual network | map(string) | no |
| enable_ddos_protection | Enable DDoS protection on the virtual network | bool | no |
| ddos_protection_plan_id | The ID of an existing DDoS protection plan to associate with the virtual network | string | no |
| ddos_protection_plan_name | The name for the DDoS protection plan when creating a new one | string | no |
| ddos_protection_plan_location | The location for the DDoS protection plan when creating a new one | string | no |
| use_global_ddos_plan | Whether to use the global shared DDoS protection plan instead of creating a new one | bool | no |
| global_ddos_plan_id | The ID of the global DDoS protection plan (passed from calling configuration) | string | no |
| log_analytics_workspace_id | Resource ID of the Log Analytics Workspace for storing Logic App diagnostics | string | yes |

## Outputs

| Name | Description |
|------|-------------|
| vnet_id | The ID of the virtual network |
| vnet_name | The name of the virtual network |
| vnet_address_space | The address space of the virtual network |
| ddos_protection_plan_id | The ID of the DDoS protection plan (if enabled) |
| ddos_protection_plan_name | The name of the DDoS protection plan (if created) |
| ddos_protection_enabled | Whether DDoS protection is enabled |

## Examples

### Basic VNet

```hcl
module "basic_vnet" {
  source = "../../module/azure/vnet"

  name                = "vnet-basic"
  address_space       = ["10.0.0.0/16"]
  location            = "East US"
  resource_group_name = "rg-example"
  log_analytics_workspace_id = "/subscriptions/.../workspaces/example"
}
```

### VNet with DDoS Protection

```hcl
module "protected_vnet" {
  source = "../../module/azure/vnet"

  name                = "vnet-protected"
  address_space       = ["10.0.0.0/16"]
  location            = "East US"
  resource_group_name = "rg-example"

  enable_ddos_protection = true
  ddos_protection_plan_name = "ddos-plan-example"

  log_analytics_workspace_id = "/subscriptions/.../workspaces/example"
}
```

### VNet with Global DDoS Plan

```hcl
module "global_ddos_vnet" {
  source = "../../module/azure/vnet"

  name                = "vnet-global-ddos"
  address_space       = ["10.0.0.0/16"]
  location            = "East US"
  resource_group_name = "rg-example"

  enable_ddos_protection = true
  use_global_ddos_plan   = true
  global_ddos_plan_id    = "/subscriptions/.../ddosProtectionPlans/global-ddos-plan"

  log_analytics_workspace_id = "/subscriptions/.../workspaces/example"
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- The module includes lifecycle protection to prevent accidental deletion
- DDoS protection can be configured using existing plans or by creating new ones
- Global DDoS plans can be shared across multiple VNets for cost optimization
- Diagnostic settings are automatically configured for monitoring and logging
