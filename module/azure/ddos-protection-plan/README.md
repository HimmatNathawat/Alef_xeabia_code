# DDoS Protection Plan Module

This module creates a reusable Azure DDoS Protection Plan that can be associated with virtual networks.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_network_ddos_protection_plan**: Creates the DDoS protection plan with:
  - Reusable plan that can protect multiple VNets
  - Protection against volumetric, protocol, and resource layer attacks
  - Lifecycle management to prevent accidental deletion

Key features:

- Standard DDoS protection for virtual networks
- Protection against DDoS attacks
- Association with multiple VNets
- Cost-effective protection for Azure resources

### `variables.tf`

Defines input variables:

- **name**: The name of the DDoS protection plan
- **location**: The Azure region for the plan
- **resource_group_name**: The resource group name
- **tags**: Tags to apply to the plan

### `outputs.tf`

Exports the following values:

- **ddos_protection_plan_id**: The ID of the DDoS protection plan
- **ddos_protection_plan_name**: The name of the plan
