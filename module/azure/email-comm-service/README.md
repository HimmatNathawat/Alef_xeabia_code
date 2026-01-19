# Email Communication Service Module

This Terraform module creates Azure Communication Services with optional Email Communication Service integration. It supports creating communication services, email services, domains, and sender usernames for email communication.

## Features

- **Communication Service**: Creates Azure Communication Service
- **Email Service**: Optional Email Communication Service creation
- **Domain Management**: Support for Azure-managed and customer-managed domains
- **Sender Usernames**: Configurable sender usernames with display names
- **Resource Group Management**: Optional resource group creation
- **Diagnostic Settings**: Optional diagnostic logging integration
- **Lifecycle Protection**: Prevents accidental deletion of critical resources

## Usage

```hcl
module "email_comm_service" {
  source = "../../module/azure/email-comm-service"

  communication_service_name = "comm-service-prod"
  resource_group_name        = "rg-communications"
  location                   = "eastus"
  data_location              = "United States"

  create_email_service = true
  email_service_name   = "email-service-prod"
  email_domain_name    = "AzureManagedDomain"
  email_domain_management = "AzureManaged"

  sender_usernames = {
    "noreply" = {
      display_name = "No Reply"
    }
    "support" = {
      display_name = "Support Team"
    }
  }

  enable_diagnostics = true
  diagnostic_log_analytics_workspace_id = "/subscriptions/.../workspaces/law-prod"

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| communication_service_name | Name of the Azure Communication Service | string | yes | - |
| resource_group_name | Name of the resource group | string | yes | - |
| location | Azure region for resources | string | no | "eastus" |
| data_location | Data location for Communication Service (e.g., United States, Europe) | string | no | "United States" |
| create_resource_group | Whether to create a new resource group | bool | no | false |
| create_email_service | Whether to create Email Communication Service | bool | no | false |
| email_service_name | Name of the Email Communication Service | string | no | null |
| email_domain_name | Email domain name (e.g., AzureManagedDomain or custom domain) | string | no | null |
| email_domain_management | Domain management type: AzureManaged or CustomerManaged | string | no | "AzureManaged" |
| user_engagement_tracking_enabled | Enable user engagement tracking for emails | bool | no | false |
| sender_usernames | Sender usernames with display names | map(object) | no | {} |
| enable_diagnostics | Enable diagnostic settings for Communication Service | bool | no | false |
| diagnostic_storage_account_id | Storage account ID for diagnostic logs | string | no | null |
| diagnostic_log_analytics_workspace_id | Log Analytics Workspace ID for diagnostics | string | no | null |
| tags | Tags to apply to resources | map(string) | no | {} |

### Sender Username Object

Each sender username object requires:
- `display_name`: Display name for the sender (string)

## Outputs

| Name | Description |
|------|-------------|
| communication_service_id | ID of the Communication Service |
| communication_service_name | Name of the Communication Service |
| communication_service_endpoint | Endpoint URL for the Communication Service |
| primary_connection_string | Primary connection string for Communication Service (sensitive) |
| secondary_connection_string | Secondary connection string for Communication Service (sensitive) |
| primary_key | Primary access key for Communication Service (sensitive) |
| secondary_key | Secondary access key for Communication Service (sensitive) |
| email_service_id | ID of the Email Communication Service |
| email_service_name | Name of the Email Communication Service |
| email_domain_id | ID of the Email Domain |
| email_domain_from_sender_domain | From sender domain for email (use for sending emails) |
| email_domain_mail_from_sender_domain | Mail from sender domain for email |
| email_domain_verification_records | DNS verification records for custom domain |
| resource_group_name | Name of the resource group |
| resource_group_location | Location of the resource group |
| data_location | Data residency location |

## Examples

### Basic Communication Service

```hcl
module "email_comm_service" {
  source = "../../module/azure/email-comm-service"

  communication_service_name = "comm-service-basic"
  resource_group_name        = azurerm_resource_group.main.name
  location                   = azurerm_resource_group.main.location
  data_location              = "United States"
}
```

### Communication Service with Email

```hcl
module "email_comm_service" {
  source = "../../module/azure/email-comm-service"

  communication_service_name = "comm-service-email"
  resource_group_name        = azurerm_resource_group.main.name
  location                   = azurerm_resource_group.main.location
  data_location              = "United States"

  create_email_service = true
  email_service_name   = "email-service"
  email_domain_name    = "AzureManagedDomain"
  email_domain_management = "AzureManaged"

  sender_usernames = {
    "noreply" = {
      display_name = "No Reply"
    }
  }
}
```

### Customer-Managed Domain

```hcl
module "email_comm_service" {
  source = "../../module/azure/email-comm-service"

  communication_service_name = "comm-service-custom"
  resource_group_name        = azurerm_resource_group.main.name
  location                   = azurerm_resource_group.main.location
  data_location              = "United States"

  create_email_service = true
  email_service_name   = "email-service-custom"
  email_domain_name    = "example.com"
  email_domain_management = "CustomerManaged"

  sender_usernames = {
    "info" = {
      display_name = "Information"
    }
    "sales" = {
      display_name = "Sales Team"
    }
  }

  enable_diagnostics = true
  diagnostic_log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
}
```

### With Resource Group Creation

```hcl
module "email_comm_service" {
  source = "../../module/azure/email-comm-service"

  communication_service_name = "comm-service-new"
  resource_group_name        = "rg-communications-new"
  location                   = "eastus"
  data_location              = "United States"
  create_resource_group      = true

  create_email_service = true
  email_service_name   = "email-service-new"
  email_domain_name    = "AzureManagedDomain"
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- Communication Service names must be globally unique
- Data location determines where data is stored (e.g., "United States", "Europe", "Asia Pacific")
- Azure-managed domains provide immediate email sending capability
- Customer-managed domains require DNS verification records (provided in outputs)
- Sender usernames are created only when email service and domain are configured
- Diagnostic settings require either storage account ID or Log Analytics Workspace ID
- Lifecycle protection prevents accidental deletion of critical resources
- Connection strings and keys are marked as sensitive outputs
