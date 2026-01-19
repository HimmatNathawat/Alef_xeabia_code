# Azure Key Vault Acmebot Certificate Module

This Terraform module deploys and configures Azure Key Vault Acmebot for automated SSL/TLS certificate provisioning and management using Let's Encrypt. It supports multiple DNS providers for domain validation including AWS Route53 and Azure DNS.

## Features

- Deploys Azure Key Vault Acmebot using the official Terraform module
- Configures DNS validation provider (Route53 or Azure DNS)
- Securely retrieves credentials from Azure Key Vault
- Supports wildcard certificates
- Provides automatic role assignment for Azure DNS (optional)
- Provides documentation and usage instructions

## Usage Examples

### Using AWS Route53 for DNS Validation

```terraform
module "wildcard_certificate_route53" {
  source = "../../module/azure/acmebot-certificate"

  # Resource groups
  resource_group_name      = "rg-devops"
  key_vault_name           = "kv-global-alef"
  key_vault_resource_group = "global-shared"
  
  # Certificate details
  certificate_domain     = "*.example.com"
  certificate_name       = "example-com"
  dns_provider           = "Route53"
  notification_email     = "admin@example.com"
  
  # Acmebot resources
  acmebot_app_name            = "func-acmebot-example"
  acmebot_storage_account_name = "stacmebotexample"
  create_app_service_plan     = true
  app_service_plan_name       = "plan-acmebot-example"
  app_service_plan_sku        = "Y1"
  
  # AWS credentials in Key Vault
  aws_access_key_secret_name = "aws-access-key"
  aws_secret_key_secret_name = "aws-secret-key"
  aws_region_secret_name     = "aws-region"
  
  # Cross-subscription configuration
  use_connectivity_provider = true
  default_provider          = azurerm
  connectivity_provider     = azurerm.connectivity
  
  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

### Using Azure DNS for Domain Validation

```terraform
module "wildcard_certificate_azure_dns" {
  source = "../../module/azure/acmebot-certificate"

  # Resource groups
  resource_group_name      = "rg-devops"
  key_vault_name           = "kv-global-alef"
  key_vault_resource_group = "global-shared"
  
  # Certificate details
  certificate_domain     = "*.example.com"
  certificate_name       = "example-com"
  dns_provider           = "AzureDNS"
  notification_email     = "admin@example.com"
  
  # Acmebot resources
  acmebot_app_name            = "func-acmebot-example"
  acmebot_storage_account_name = "stacmebotexample"
  create_app_service_plan     = true
  app_service_plan_name       = "plan-acmebot-example"
  app_service_plan_sku        = "Y1"
  
  # Azure DNS configuration
  azure_dns_zone_name         = "example.com"
  azure_dns_resource_group    = "rg-dns"
  
  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| resource_group_name | Resource group for Acmebot deployment | string | yes |
| key_vault_name | Azure Key Vault name where certificates will be stored | string | yes |
| key_vault_resource_group | Resource group containing the Key Vault | string | yes |
| certificate_domain | Domain for the certificate (can include wildcards) | string | yes |
| certificate_name | Name for the certificate in Key Vault | string | yes |
| dns_provider | DNS provider for domain validation (Route53 or AzureDNS) | string | yes |
| notification_email | Email for certificate expiry notifications | string | yes |
| acmebot_app_name | Name for the Function App running Acmebot | string | yes |
| acmebot_storage_account_name | Storage account for Acmebot | string | yes |

## Additional Configuration

For AWS Route53 configuration, the following secrets must exist in the specified Key Vault:
- AWS Access Key
- AWS Secret Key
- AWS Region

For Azure DNS configuration, appropriate RBAC permissions will be assigned automatically if requested.
