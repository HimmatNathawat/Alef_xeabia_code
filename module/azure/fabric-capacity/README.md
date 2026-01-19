# Fabric Capacity Module

This module creates a Microsoft Fabric (Power BI Premium) capacity using Azure Resource Manager template deployment.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_resource_group_template_deployment**: Uses ARM template deployment to create Fabric capacity with:
  - JSON template content embedded in Terraform
  - Configurable SKU (F2, F4, F8, F16, F32, F64, F128)
  - Administration members configuration
  - Automatic tagging with timestamp
  - Deployment mode configuration

Key features:

- Microsoft Fabric (Power BI Premium) capacity provisioning
- Configurable capacity SKUs
- Admin member management
- Embedded ARM template for provider compatibility

### `variables.tf`

Defines input variables:

- **deployment_name**: Name for the deployment resource
- **resource_group_name**: Resource group name
- **deployment_mode**: Deployment mode (Incremental or Complete)
- **fabric_capacity_name**: Name of the Fabric capacity
- **location**: Azure region
- **resource_type**: Type of resource to deploy
- **api_version**: API version for the resource
- **template_schema**: ARM template schema
- **content_version**: Content version
- **sku_name**: SKU name (F2, F4, F8, etc.)
- **sku_tier**: SKU tier (Fabric or F)
- **admin_emails**: List of administrator email addresses
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **fabric_capacity_deployment_outputs**: Outputs from the deployment
- **fabric_capacity_resource_id**: Resource ID of the capacity
