# Network Security Group Module

This module creates Azure Network Security Groups (NSG) with security rules.

## Files

### `main.tf`

Contains the main resource definitions:

- **azurerm_network_security_group**: Creates the network security group with configurable security rules

Key features:

- Supports multiple inbound and outbound security rules
- Dynamic rule creation based on input variables
- Automatic tagging with lifecycle management

### `variables.tf`

Defines input variables:

- **name**: The name of the network security group
- **resource_group_name**: The name of the resource group
- **location**: The Azure region for the NSG
- **security_rules**: List of security rules to apply
- **tags**: Tags to apply to the NSG

### `outputs.tf`

Exports the following values:

- **network_security_group_id**: The ID of the network security group
- **network_security_group_name**: The name of the network security group
