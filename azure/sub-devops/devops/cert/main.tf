# Use the certificate module to create a wildcard certificate for *.nprd.alefed.com
locals {
  tags = {
    Purpose     = "devops-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# DNS Provider to use
variable "dns_provider" {
  description = "DNS provider to use for certificate validation"
  type        = string
  default     = "Route53"
}

# Current client configuration
data "azurerm_client_config" "current" {}


# Reference to existing resource group
data "azurerm_resource_group" "cert_rg" {
  name     = "rg-devops"
  provider = azurerm
}

# Reference to existing Key Vault
data "azurerm_key_vault" "cert_kv" {
  name                = "kv-alef-devops"
  resource_group_name = "rg-devops"
}

# Get AWS credentials from Key Vault
data "azurerm_key_vault_secret" "aws_access_key" {
  name         = "aws-nprd-access-key"
  key_vault_id = data.azurerm_key_vault.cert_kv.id
}

data "azurerm_key_vault_secret" "aws_secret_key" {
  name         = "aws-nprd-secret-key"
  key_vault_id = data.azurerm_key_vault.cert_kv.id
}

data "azurerm_key_vault_secret" "aws_region" {
  name         = "aws-nprd-region"
  key_vault_id = data.azurerm_key_vault.cert_kv.id
}

# Deploy the certificate module
module "nprd_alefed_certificate" {
  source = "../../../../module/azure/acmebot-certificate"

  # Resource groups
  resource_group_name       = data.azurerm_resource_group.cert_rg.name
  resource_group_location   = data.azurerm_resource_group.cert_rg.location
  key_vault_name            = data.azurerm_key_vault.cert_kv.name
  key_vault_resource_group  = data.azurerm_key_vault.cert_kv.resource_group_name
  key_vault_id              = data.azurerm_key_vault.cert_kv.id
  key_vault_uri             = data.azurerm_key_vault.cert_kv.vault_uri
  
  # Certificate details
  certificate_domain     = "*.nprd.alefed.com"
  certificate_name       = "nprd-alefed-com"
  notification_email     = "devops@alefed.com"
  
  # Acmebot resources
  acmebot_app_name            = "acmebot-nprd-alefed"
  acmebot_storage_account_name = "stacmebotnprdalefed"
  create_app_service_plan     = true
  app_service_plan_name       = "plan-acmebot-nprd-alefed"
  app_service_plan_sku        = "Y1"  # Consumption plan
  
  # AWS credentials (retrieved from Key Vault)
  dns_provider           = "Route53"
  aws_access_key_value = data.azurerm_key_vault_secret.aws_access_key.value
  aws_secret_key_value = data.azurerm_key_vault_secret.aws_secret_key.value
  aws_region_value     = data.azurerm_key_vault_secret.aws_region.value

  tags = local.tags
}
