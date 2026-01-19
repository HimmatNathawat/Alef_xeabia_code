# Azure Container Registry Deployment
# Deploys ACR in DevOps subscription with Key Vault integration for credential management
# ACR admin credentials are stored in Key Vault (kv-nprod) and accessed via managed identity
#
# Key Vault Integration:
# - ACR admin password is generated and stored in Key Vault as 'acr-admin-password'
# - ACR managed identity has 'Key Vault Secrets User' role to access credentials
# - Admin username is available as ACR output: module.acr_registry.acr_admin_username
# - Admin password can be retrieved from Key Vault using the secret name
# - RBAC role assignment is managed as a resource block in this file

# Data sources for existing resources
data "azurerm_resource_group" "acr_rg" {
  name = "rg-devops"
}

data "azurerm_virtual_network" "devops_vnet" {
  name                = "vnet-devops"
  resource_group_name = data.azurerm_resource_group.acr_rg.name
}

data "azurerm_subnet" "devops_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.devops_vnet.name
  resource_group_name  = data.azurerm_resource_group.acr_rg.name
}

# Get DNS zone for ACR private endpoint 
data "azurerm_private_dns_zone" "acr_dns_zone" {
  name                = "privatelink.azurecr.io"
  resource_group_name = "rg-prod"
  provider            = azurerm.dns_prod
}

# Data source for Key Vault
data "azurerm_key_vault" "devops_keyvault" {
  name                = "kv-alef-devops"
  resource_group_name = "rg-devops"
}
# ACR Module
module "acr_registry" {
  source = "../../../../module/azure/acr"

  # Basic Configuration (from screenshot)
  registry_name        = "alefdevopsacrprd"
  resource_group_name  = data.azurerm_resource_group.acr_rg.name
  location            = "UAE North"  
  sku                 = "Premium"
  admin_enabled       = false

  # Network Configuration (from screenshot)
  public_network_access_enabled = false

  # Encryption Configuration removed - not supported in current Azure provider version

  # Identity Configuration (from screenshot)
  identity_type = "SystemAssigned"

  # Key Vault Integration
  enable_key_vault_integration = true
  key_vault_id                = data.azurerm_key_vault.devops_keyvault.id
  key_vault_secret_name       = "acr-admin-password-nprd"


  # Retention and Trust Policies removed - these are separate resources

  # Tags
  tags = {
    Purpose     = "container-registry"
    Owner       = "platform-team"
    Build       = "IAC"
    Environment = "Devops"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

# ACR Key Vault integration is now managed within the ACR module
# The module handles the RBAC role assignment automatically when enabled


# Private Endpoint Module
module "acr_private_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Basic Configuration
  target_resource_id  = module.acr_registry.acr_id
  resource_group_name = data.azurerm_resource_group.acr_rg.name
  location            = "UAE North"
  subnet_id           = data.azurerm_subnet.devops_subnet.id

  # Private Endpoints Configuration
  endpoints = {
    acr = {
      endpoint_name    = "pe-alefdevopsacr-prd"
      connection_name  = "psc-alefdevopsacr-prd"
      subresource_name = "registry"
      dns_zone_group = {
        group_name  = "acr-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.acr_dns_zone.id
      }
    }
  }

  # Tags
  tags = {
    Purpose     = "container-registry-private-endpoint"
    Owner       = "platform-team"
    Build       = "IAC"
    Environment = "Devops"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

module "github_oidc_for_acr" {
  source       = "../../../../module/azure/github-oidc-identity"
  display_name = "github-acr-pusher-qa"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  create_az_ad_app_password = true
  display_name_for_app_pswd = "github-client-secret-qa"
  end_date_for_pswd_renewal = "2027-09-18T01:02:03Z" # 2 years"
role_assignments = {
  acr_push = {
    scope              = module.acr_registry.acr_id
    role_definition_name = "AcrPush"
  }
  kv_secret_reader = {
    scope              = data.azurerm_key_vault.devops_keyvault.id
    role_definition_name = "Key Vault Secrets User"
  }
  kv_cert_reader = {
    scope              = data.azurerm_key_vault.devops_keyvault.id
    role_definition_name = "Key Vault Certificate User"
  }
  kv_crypto_user = {
    scope              = data.azurerm_key_vault.devops_keyvault.id
    role_definition_name = "Key Vault Crypto User"
  }
}
}