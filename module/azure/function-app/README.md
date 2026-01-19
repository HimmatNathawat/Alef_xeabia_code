# Azure Function App Module

This Terraform module creates an Azure Linux Function App with optional Application Insights and VNet integration.

## Features

- **Serverless Compute**: Consumption or dedicated hosting plans
- **Multiple Runtimes**: Support for Python, Node.js, and .NET
- **VNet Integration**: Secure networking with VNet route-all configuration
- **Application Insights**: Optional monitoring and diagnostics
- **Managed Identity**: Secure connections without storing credentials
- **HTTPS Enforcement**: Security-first configuration
- **Flexible Configuration**: Environment-specific app settings and connection strings

## Usage

```hcl
module "function_app" {
  source = "../../module/azure/function-app"

  # Basic Configuration
  function_app_name  = "func-example"
  resource_group_name = "rg-example"
  location          = "East US"
  service_plan_id   = azurerm_service_plan.example.id

  # Storage Configuration
  storage_account_name = "stfuncstorage"
  storage_account_key  = azurerm_storage_account.example.primary_access_key

  # Security Configuration
  https_only = true
  identity_type = "SystemAssigned"
  vnet_route_all_enabled = true

  # Application Insights
  application_insights_enabled = true
  application_insights_name    = "ai-example"
  log_analytics_workspace_id   = "/subscriptions/.../workspaces/example"

  # Runtime Configuration
  functions_worker_runtime = "python"
  python_version          = "3.11"

  # App Settings
  app_settings = {
    "FUNCTIONS_WORKER_RUNTIME" = "python"
    "WEBSITE_RUN_FROM_PACKAGE" = "1"
    "ENVIRONMENT"              = "Production"
  }

  # Connection Strings
  connection_strings = [
    {
      name  = "DatabaseConnection"
      type  = "SQLServer"
      value = "Server=...;Database=...;"
    }
  ]

  tags = {
    Environment = "Production"
    Purpose     = "Serverless"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| function_app_name | Name of the Function App | string | yes |
| resource_group_name | Resource group name | string | yes |
| location | Azure region | string | yes |
| service_plan_id | Service plan ID | string | yes |
| storage_account_name | Storage account name | string | yes |
| storage_account_key | Storage account key (sensitive) | string | no |
| storage_account_access_key | Alternative access key | string | no |
| https_only | Require HTTPS | bool | no |
| identity_type | Identity type (SystemAssigned, UserAssigned) | string | no |
| vnet_route_all_enabled | Enable VNet route-all | bool | no |
| application_insights_enabled | Enable Application Insights | bool | no |
| application_insights_name | Application Insights name | string | no |
| log_analytics_workspace_id | Log Analytics workspace ID | string | no |
| functions_worker_runtime | Worker runtime (python, node, dotnet) | string | no |
| python_version | Python version (if using Python) | string | no |
| node_version | Node.js version (if using Node) | string | no |
| app_settings | Map of app settings | map(string) | no |
| connection_strings | List of connection strings | list(object) | no |
| tags | Tags to apply | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| function_app_id | The ID of the Function App |
| function_app_name | The name of the Function App |
| function_app_hostname | The hostname |
| application_insights_id | Application Insights ID (if created) |

## Examples

### Basic Function App

```hcl
module "basic_function_app" {
  source = "../../module/azure/function-app"

  function_app_name  = "func-basic"
  resource_group_name = "rg-example"
  location          = "East US"
  service_plan_id   = azurerm_service_plan.example.id
  storage_account_name = "stfuncstorage"
}
```

### Python Function App with Application Insights

```hcl
module "python_function_app" {
  source = "../../module/azure/function-app"

  function_app_name  = "func-python"
  resource_group_name = "rg-example"
  location          = "East US"
  service_plan_id   = azurerm_service_plan.example.id
  storage_account_name = "stfuncstorage"

  functions_worker_runtime = "python"
  python_version          = "3.11"

  application_insights_enabled = true
  application_insights_name    = "ai-python-func"

  app_settings = {
    "FUNCTIONS_WORKER_RUNTIME" = "python"
    "WEBSITE_RUN_FROM_PACKAGE" = "1"
  }
}
```

### Node.js Function App with VNet Integration

```hcl
module "nodejs_function_app" {
  source = "../../module/azure/function-app"

  function_app_name  = "func-nodejs"
  resource_group_name = "rg-example"
  location          = "East US"
  service_plan_id   = azurerm_service_plan.example.id
  storage_account_name = "stfuncstorage"

  functions_worker_runtime = "node"
  node_version          = "18"

  vnet_route_all_enabled = true
  https_only = true
  identity_type = "SystemAssigned"

  app_settings = {
    "FUNCTIONS_WORKER_RUNTIME" = "node"
    "WEBSITE_RUN_FROM_PACKAGE" = "1"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- Function Apps require a storage account for runtime and state management
- VNet integration provides secure networking capabilities
- Application Insights enables comprehensive monitoring and diagnostics
- Managed identity eliminates the need to store connection credentials
- HTTPS-only enforcement enhances security posture
