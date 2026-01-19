# Azure Key Vault Acmebot Certificate Module
# Provisions infrastructure for automated SSL/TLS certificate management

# Get current client configuration
data "azurerm_client_config" "current" {}

# Note: We will let the keyvault_acmebot module create the App Service Plan

# Prepare app settings based on DNS provider
locals {
  # Route53 configuration
  route53_settings = var.dns_provider == "Route53" ? {
    "access_key" = var.aws_access_key_value
    "secret_key" = var.aws_secret_key_value
    "region"     = var.aws_region_value
  } : {}

  # Azure DNS configuration
  azure_dns_settings = var.dns_provider == "AzureDNS" && var.azure_dns_subscription_id != "" ? {
    "subscription_id" = var.azure_dns_subscription_id
  } : {"subscription_id" = ""}

  # Base settings for Acmebot
  base_settings = {
    "WEBSITE_RUN_FROM_PACKAGE" = "1"
  }

  # Merged settings based on provider
  provider_settings = var.dns_provider == "Route53" ? local.route53_settings : (
    var.dns_provider == "AzureDNS" ? local.azure_dns_settings : var.custom_app_settings
  )

  # Final merged app settings
  app_settings = merge(local.base_settings, local.provider_settings)
}

# If using AzureDNS, assign DNS Zone Contributor role to Acmebot if enabled
# Note: We'll need the function app ID which is output from the module
resource "azurerm_role_assignment" "dns_zone_contributor" {
  count                = var.dns_provider == "AzureDNS" && var.azure_dns_zone_id != "" && var.azure_dns_auto_role_assignment ? 1 : 0
  scope                = var.azure_dns_zone_id
  role_definition_name = "DNS Zone Contributor"
  principal_id         = module.keyvault_acmebot.principal_id
}

# Deploy Key Vault Acmebot
module "keyvault_acmebot" {
  source  = "shibayan/keyvault-acmebot/azurerm"
  version = var.acmebot_module_version

  # Required parameters
  app_base_name       = var.acmebot_app_name
  resource_group_name = var.resource_group_name
  location            = var.resource_group_location
  vault_uri           = var.key_vault_uri
  mail_address        = var.notification_email

  # Optional parameters
  additional_tags = var.tags
  webhook_url     = var.webhook_url

  route_53   = local.route53_settings
  azure_dns = local.azure_dns_settings
}

# Documentation for creating certificate
resource "azurerm_resource_group_template_deployment" "cert_documentation" {
  name                = "${var.certificate_name}-doc"
  resource_group_name = var.resource_group_name
  deployment_mode     = "Incremental"
  template_content    = <<TEMPLATE
{
  "$schema": "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#",
  "contentVersion": "1.0.0.0",
  "resources": [],
  "outputs": {
    "certificateInfo": {
      "type": "string",
      "value": "Certificate for ${var.certificate_domain} managed by Key Vault Acmebot"
    },
    "acmebotInstructions": {
      "type": "string",
      "value": "Access the Acmebot dashboard at https://${var.acmebot_app_name}.azurewebsites.net/dashboard to create the certificate"
    },
    "domainName": {
      "type": "string",
      "value": "${var.certificate_domain}"
    },
    "dnsProvider": {
      "type": "string",
      "value": "${var.dns_provider}"
    },
    "keyVaultName": {
      "type": "string",
      "value": "${var.key_vault_name}"
    },
    "dnsConfigInfo": {
      "type": "string",
      "value": "${var.dns_provider == "AzureDNS" ? "Using Azure DNS for validation in zone: ${var.azure_dns_zone_name}" : "Using Route53 for validation"}"
    }
  }
}
TEMPLATE

  tags = merge(var.tags, {
    "CertificateDomain" = var.certificate_domain
  })

  depends_on = [
    module.keyvault_acmebot
  ]
}
