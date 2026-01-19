# Web App Container Module

This Terraform module creates an Azure Linux Web App configured to run containerized applications. It supports VNet integration, private endpoints, managed identity authentication with Azure Container Registry (ACR), diagnostic settings, and health checks.

## Features

- **Container Support**: Deploy containerized applications from Docker Hub or Azure Container Registry
- **VNet Integration**: Regional VNet integration for outbound traffic
- **Managed Identity**: System-assigned managed identity for ACR authentication
- **Health Checks**: Configurable health check paths and eviction settings
- **Diagnostic Settings**: Optional diagnostic logging to Storage Account or Log Analytics
- **ACR Integration**: Automatic RBAC assignment for ACR image pulling
- **Network Security**: Configurable public network access and IP restrictions
- **Lifecycle Protection**: Prevents accidental deletion

## Usage

```hcl
module "web_app_container" {
  source = "../../module/azure/web-app-container"

  app_name            = "webapp-container-prod"
  resource_group_name = "rg-apps"
  location           = "East US"
  service_plan_id     = azurerm_service_plan.main.id

  # Container Configuration
  docker_image_name        = "myregistry.azurecr.io/myapp:v1.0.0"
  docker_registry_url      = "https://myregistry.azurecr.io"
  use_managed_identity_for_acr = true
  acr_id                   = azurerm_container_registry.main.id
  container_port           = 8080
  startup_command          = "gunicorn app:app --bind 0.0.0.0:8080"

  # Networking
  public_network_access_enabled = true
  vnet_integration_subnet_id     = azurerm_subnet.app_integration.id
  vnet_route_all_enabled         = true

  # Health Check
  health_check_path                 = "/health"
  health_check_eviction_time_in_min  = 10

  # Diagnostics
  enable_diagnostic_settings = true
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| app_name | Web App name (must be globally unique) | string | yes | - |
| resource_group_name | Target resource group name | string | yes | - |
| location | Azure region (e.g., UAE North) | string | yes | - |
| service_plan_id | Resource ID of the existing App Service Plan | string | yes | - |
| docker_image_name | Image name including tag, e.g. 'repo/app:latest' | string | yes | - |
| docker_registry_url | Container registry URL, e.g. 'https://\<acr\>.azurecr.io' | string | no | null |
| docker_registry_username | Registry username when not using Managed Identity | string | no | null |
| docker_registry_password | Registry password when not using Managed Identity | string | no | null |
| use_managed_identity_for_acr | Use a managed identity to pull from ACR | bool | no | false |
| acr_id | The ACR from which image has to be extracted | string | yes | - |
| container_port | Container port exposed by the image (sets WEBSITES_PORT) | number | no | 80 |
| startup_command | Optional startup command (site_config.app_command_line) | string | no | null |
| app_settings | Additional application settings | map(string) | no | {} |
| public_network_access_enabled | Enable public network access on the Web App | bool | no | true |
| vnet_integration_subnet_id | Subnet ID for Regional VNet Integration (outbound) | string | no | null |
| vnet_image_pull_enabled | Should the traffic for the image pull be routed over virtual network | bool | no | false |
| virtual_network_backup_restore_enabled | Enable VNet backup/restore | bool | no | false |
| health_check_path | The path to be checked for this health check | string | no | null |
| health_check_eviction_time_in_min | Time in minutes that a node is unhealthy before being removed | number | no | null |
| ip_restriction_default_action | Default action for traffic (Allow, Deny) | string | no | "Allow" |
| enable_diagnostic_settings | Create diagnostic settings for the Web App | bool | no | false |
| storage_account_id_sa | Target Storage Account ID for diagnostics | string | no | null |
| log_analytics_workspace_id | Target LAW for diagnostics | string | no | null |
| diagnostic_log_categories | Log categories to enable on diagnostic settings | list(string) | no | See below |
| diagnostic_metric_categories | Metric categories to enable on diagnostic settings | list(string) | no | ["AllMetrics"] |
| detailed_error_messages | Enable or disable detailed error messages | bool | no | false |
| failed_request_tracing | Enable or disable failed request tracing | bool | no | false |
| retention_in_days | Number of days to retain HTTP log files | number | no | 0 |
| retention_in_mb | Max size in MB for HTTP log file retention | number | no | 35 |
| tags | Tags to apply | map(string) | no | {} |

### Default Diagnostic Log Categories

- `AppServiceHTTPLogs`
- `AppServiceConsoleLogs`
- `AppServiceAppLogs`
- `AppServiceAuditLogs`
- `AppServiceIPSecAuditLogs`
- `AppServicePlatformLogs`

## Outputs

| Name | Description |
|------|-------------|
| web_app_id | Resource ID of the Linux Web App |
| web_app_name | Name of the Linux Web App |
| web_app_default_hostname | Default hostname (FQDN) for the Web App |
| web_app_service_plan_id | The App Service Plan ID the Web App is assigned to |
| web_app_app_settings | Map of app settings configured on the Web App |
| web_app_container_image | Configured container image name |
| web_app_container_registry_url | Configured container registry URL (if provided) |
| web_app_use_managed_identity_for_acr | Whether the site config is set to use managed identity for container registry |
| web_app_startup_command | Container startup command (app_command_line) |
| web_app_vnet_integration_subnet_id | Subnet ID used for regional VNet integration (if provided) |
| web_app_tags | Tags on the Web App (including the auto-generated Created tag) |
| web_app_diagnostic_setting_id | ID of the monitor diagnostic setting for the Web App, if created |
| principal_id | The Managed Identity Principal ID of the web App |

## Examples

### Basic Container App

```hcl
module "web_app_container" {
  source = "../../module/azure/web-app-container"

  app_name            = "webapp-basic"
  resource_group_name = azurerm_resource_group.main.name
  location           = azurerm_resource_group.main.location
  service_plan_id     = azurerm_service_plan.main.id
  acr_id              = azurerm_container_registry.main.id

  docker_image_name        = "myregistry.azurecr.io/myapp:latest"
  docker_registry_url      = "https://myregistry.azurecr.io"
  use_managed_identity_for_acr = true
  container_port           = 8080
}
```

### Docker Hub Image

```hcl
module "web_app_container" {
  source = "../../module/azure/web-app-container"

  app_name            = "webapp-dockerhub"
  resource_group_name = azurerm_resource_group.main.name
  location           = azurerm_resource_group.main.location
  service_plan_id     = azurerm_service_plan.main.id
  acr_id              = azurerm_container_registry.main.id

  docker_image_name = "nginx:latest"
  # docker_registry_url is null for Docker Hub
  container_port = 80
}
```

### With VNet Integration

```hcl
module "web_app_container" {
  source = "../../module/azure/web-app-container"

  app_name            = "webapp-vnet"
  resource_group_name = azurerm_resource_group.main.name
  location           = azurerm_resource_group.main.location
  service_plan_id     = azurerm_service_plan.main.id
  acr_id              = azurerm_container_registry.main.id

  docker_image_name        = "myregistry.azurecr.io/myapp:v1.0.0"
  docker_registry_url      = "https://myregistry.azurecr.io"
  use_managed_identity_for_acr = true

  vnet_integration_subnet_id = azurerm_subnet.app_integration.id
  vnet_route_all_enabled      = true
  vnet_image_pull_enabled     = true
}
```

### With Health Checks and Diagnostics

```hcl
module "web_app_container" {
  source = "../../module/azure/web-app-container"

  app_name            = "webapp-monitored"
  resource_group_name = azurerm_resource_group.main.name
  location           = azurerm_resource_group.main.location
  service_plan_id     = azurerm_service_plan.main.id
  acr_id              = azurerm_container_registry.main.id

  docker_image_name        = "myregistry.azurecr.io/myapp:v1.0.0"
  docker_registry_url      = "https://myregistry.azurecr.io"
  use_managed_identity_for_acr = true

  health_check_path                 = "/health"
  health_check_eviction_time_in_min = 10

  enable_diagnostic_settings = true
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  storage_account_id_sa      = azurerm_storage_account.diagnostics.id

  detailed_error_messages = true
  failed_request_tracing  = true
  retention_in_days       = 30
}
```

### With Custom App Settings

```hcl
module "web_app_container" {
  source = "../../module/azure/web-app-container"

  app_name            = "webapp-custom"
  resource_group_name = azurerm_resource_group.main.name
  location           = azurerm_resource_group.main.location
  service_plan_id     = azurerm_service_plan.main.id
  acr_id              = azurerm_container_registry.main.id

  docker_image_name        = "myregistry.azurecr.io/myapp:v1.0.0"
  docker_registry_url      = "https://myregistry.azurecr.io"
  use_managed_identity_for_acr = true

  app_settings = {
    "ENVIRONMENT"     = "production"
    "API_URL"         = "https://api.example.com"
    "LOG_LEVEL"       = "INFO"
    "DATABASE_URL"    = "@Microsoft.KeyVault(SecretUri=https://kv.vault.azure.net/secrets/db-connection/)"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- Web App names must be globally unique
- Container images can be from Docker Hub (no registry URL) or ACR
- Managed identity is recommended for ACR authentication (more secure)
- VNet integration enables outbound traffic routing through the VNet
- Health checks help identify and remove unhealthy instances
- Diagnostic settings require either storage account or Log Analytics Workspace
- The module automatically assigns "Container Registry Repository Reader" role to the managed identity
- Lifecycle protection prevents accidental deletion
- Container startup commands are useful for custom entry points
- App settings can reference Key Vault secrets using the `@Microsoft.KeyVault()` syntax
- The module sets `WEBSITES_ENABLE_APP_SERVICE_STORAGE = false` by default
- Container port is set via `WEBSITES_PORT` app setting
