# Service Plan Module

This module creates an Azure App Service Plan (formerly App Service Plan) for hosting App Services, Function Apps, and Web Apps.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_service_plan**: Creates the App Service Plan with:
  - Configurable OS type (Windows or Linux)
  - Flexible SKU selection
  - Support for various pricing tiers

Key features:

- Support for multiple workloads (Web Apps, Functions, App Services)
- Configurable compute resources
- Windows and Linux support
- Different SKU tiers (Free, Shared, Basic, Standard, Premium)

### `variables.tf`

Defines input variables:

- **service_plan_name**: Name of the service plan
- **location**: Azure region
- **resource_group_name**: Resource group name
- **os_type**: OS type (Windows or Linux)
- **sku_name**: SKU name (e.g., EP1, S1, P1v2, etc.)
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **service_plan_id**: The ID of the service plan
- **service_plan_name**: The name of the service plan
