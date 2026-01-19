variable "resource_group_name" {
  description = "The name of the resource group where Acmebot will be deployed"
  type        = string
}

variable "key_vault_name" {
  description = "The name of the Key Vault where certificates will be stored"
  type        = string
}

variable "key_vault_resource_group" {
  description = "The resource group containing the Key Vault"
  type        = string
}

variable "key_vault_id" {
  description = "The ID of the Key Vault where certificates will be stored"
  type        = string
  default     = ""
}

variable "key_vault_uri" {
  description = "The URI of the Key Vault where certificates will be stored"
  type        = string
  default     = ""
}

variable "certificate_domain" {
  description = "The domain for the certificate (can be a wildcard)"
  type        = string
}

variable "certificate_name" {
  description = "The name for the certificate in Key Vault (without wildcard characters)"
  type        = string
}

variable "dns_provider" {
  description = "The DNS provider to use for domain validation (Route53, AzureDNS, etc.)"
  type        = string
  default     = "Route53"
}

variable "notification_email" {
  description = "Email address for certificate notifications"
  type        = string
}

variable "acmebot_app_name" {
  description = "Name for the Acmebot function app"
  type        = string
}

variable "acmebot_storage_account_name" {
  description = "Name for the Acmebot storage account"
  type        = string
}

variable "create_app_service_plan" {
  description = "Whether to create a new App Service Plan for Acmebot"
  type        = bool
  default     = true
}

variable "app_service_plan_name" {
  description = "Name for the App Service Plan (if creating one)"
  type        = string
  default     = ""
}

variable "existing_app_service_plan_id" {
  description = "ID of an existing App Service Plan to use (if not creating one)"
  type        = string
  default     = ""
}

variable "app_service_plan_sku" {
  description = "SKU for the App Service Plan (if creating one)"
  type        = string
  default     = "Y1"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "acmebot_module_version" {
  description = "Version of the shibayan/keyvault-acmebot/azurerm module to use"
  type        = string
  default     = "~> 3.0"
}

#
# AWS Route53 Configuration Variables
#
variable "aws_access_key_value" {
  description = "AWS access key value for Route53"
  type        = string
  default     = ""
  sensitive   = true
}

variable "aws_secret_key_value" {
  description = "AWS secret key value for Route53"
  type        = string
  default     = ""
  sensitive   = true
}

variable "aws_region_value" {
  description = "AWS region for Route53"
  type        = string
  default     = ""
}

#
# Azure DNS Configuration Variables
#
variable "azure_dns_zone_name" {
  description = "The name of the Azure DNS zone for certificate validation (when using AzureDNS)"
  type        = string
  default     = ""
}

variable "azure_dns_zone_resource_group" {
  description = "The resource group containing the Azure DNS zone"
  type        = string
  default     = ""
}

variable "azure_dns_subscription_id" {
  description = "The subscription ID where the Azure DNS zone is located"
  type        = string
  default     = ""
}

variable "azure_dns_use_service_principal" {
  description = "Whether to use a service principal for Azure DNS access instead of managed identity"
  type        = bool
  default     = false
}

variable "azure_dns_tenant_id" {
  description = "Azure tenant ID for DNS service principal"
  type        = string
  default     = ""
}

variable "azure_dns_client_id" {
  description = "Client ID for DNS service principal"
  type        = string
  default     = ""
}

variable "azure_dns_client_secret" {
  description = "Client secret for DNS service principal"
  type        = string
  default     = ""
}

variable "azure_dns_auto_role_assignment" {
  description = "Whether to automatically assign DNS Zone Contributor role to Acmebot for Azure DNS"
  type        = bool
  default     = true
}

variable "azure_dns_zone_id" {
  description = "The ID of the Azure DNS zone for certificate validation"
  type        = string
  default     = ""
}

#
# General Variables
#
variable "webhook_url" {
  description = "Webhook URL for notifications"
  type        = string
  default     = null
}

variable "custom_app_settings" {
  description = "Custom app settings for the function app (used for custom DNS providers)"
  type        = map(string)
  default     = {}
}

variable "resource_group_location" {
  description = "The location of the resource group"
  type        = string
}
