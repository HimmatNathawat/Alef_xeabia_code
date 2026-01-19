# Route Table Association Module

This module associates a route table with one or more subnets in Azure.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_subnet_route_table_association**: Associates the route table with subnets

Key features:

- Supports associating a route table with multiple subnets
- Simple association resource

### `variables.tf`

Defines input variables:

- **route_table_id**: ID of the route table to associate
- **subnet_ids**: List of subnet IDs to associate with the route table

### `outputs.tf`

Exports the following values:

- **association_ids**: IDs of the route table associations
