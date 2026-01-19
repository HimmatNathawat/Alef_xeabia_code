
locals {
  tags = {
    Purpose     = "bigdata-prod-secrets-management"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "key-vault"
    ModifiedBy  = "OpenTofu"
  }
}
# Generate secure random password for PostgreSQL administrator
resource "random_password" "postgres_admin_password" {
  length  = 32
  special = true
  upper   = true
  lower   = true
  numeric = true
}


# Generate secure random password for VM administrator
resource "random_password" "vm_admin_password" {
  length  = 32
  special = true
  upper   = true
  lower   = true
  numeric = true
}

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}


data "azurerm_resource_group" "bg_prod_rg" {
  name = "rg-bg-prod"
}
data "azurerm_storage_account" "sa" {
  name                = "salogbgprod"
  resource_group_name = data.azurerm_resource_group.bg_prod_rg.name
}
# Data source to get the subnet for private endpoint

data "azurerm_subnet" "pe_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = "vnet-bg-prod"
  resource_group_name  = "rg-bg-prod"
}
data "azurerm_private_dns_zone" "kv" {
  name                = "privatelink.vaultcore.azure.net"
  provider            = azurerm.connectivity
  resource_group_name = "rg-prod"
}


# Key Vault Module
# Note: Log Analytics workspace (law-nprod) must be deployed first
module "bg_prod_keyvault" {
  source = "../../../../module/azure/keyvault"

  name                = "kv-alef-bg-prod"
  location            = "UAE North"
  resource_group_name = "rg-bg-prod"

  # SKU Configuration
  sku_name = "standard" # standard or premium

  # Security Configuration
  soft_delete_retention_days = 7
  purge_protection_enabled   = true

  # Access Control - Keep RBAC (cannot change permission model after creation)
  enable_rbac_authorization = true

  # Access Policies - Disabled when using RBAC
  access_policies = []

  network_acls = {
    default_action             = "Deny" # TODO: Change to "Deny" after PE is working
    bypass                     = "AzureServices"
    ip_rules                   = []
    virtual_network_subnet_ids = [] # Allow only PE subnet
  }

  public_network_access_enabled = false
  # Private Endpoint Configuration - Disabled (using separate PE module instead)
  enable_private_endpoint    = false
  private_endpoint_subnet_id = data.azurerm_subnet.pe_subnet.id
  private_dns_zone_ids       = [data.azurerm_private_dns_zone.kv.id]

  # Diagnostic Settings - Enabled with Log Analytics workspace
  enable_diagnostic_settings = true
  storage_account_id         = data.azurerm_storage_account.sa.id

  # RBAC Configuration
  assign_admin_role  = true
  admin_principal_id = data.azurerm_client_config.current.object_id


  # Tags
  tags = local.tags
}


resource "azurerm_key_vault_secret" "postgres_admin_password" {
  name         = "postgres-admin-password"
  value        = random_password.postgres_admin_password.result
  key_vault_id = module.bg_prod_keyvault.key_vault_id

  depends_on = [module.bg_prod_keyvault]

  tags = local.tags
}


# Store VM administrator password in Key Vault
resource "azurerm_key_vault_secret" "vm_admin_password" {
  name         = "vm-admin-password"
  value        = random_password.vm_admin_password.result
  key_vault_id = module.bg_prod_keyvault.key_vault_id

  depends_on = [module.bg_prod_keyvault]

  tags = local.tags
}


resource "azurerm_key_vault_certificate" "signing-key" {
  name         = "alef-image-sign-self-cert"
  key_vault_id = module.bg_prod_keyvault.key_vault_id

  certificate_policy {
    issuer_parameters {
      name = "Self"
    }

    key_properties {
      exportable = false
      key_size   = 2048
      key_type   = "RSA"
      reuse_key  = true
    }

    lifetime_action {
      action {
        action_type = "AutoRenew"
      }

      trigger {
        days_before_expiry = 30
      }
    }

    secret_properties {
      content_type = "application/x-pem-file"
    }

    x509_certificate_properties {
      # Server Authentication = 1.3.6.1.5.5.7.3.1
      # Client Authentication = 1.3.6.1.5.5.7.3.2
      extended_key_usage = ["1.3.6.1.5.5.7.3.3"]

      key_usage = [
        "digitalSignature"
      ]


      subject            = "CN=alefed.com"
      validity_in_months = 36
    }
  }
}

# Private Endpoint for Key Vault using reusable PE module
module "keyvault_private_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Ensure Key Vault is created first
  depends_on = [module.bg_prod_keyvault]

  location            = "UAE North"
  resource_group_name = "rg-bg-prod"
  subnet_id           = data.azurerm_subnet.pe_subnet.id
  target_resource_id  = module.bg_prod_keyvault.key_vault_id

  # Endpoints Configuration
  endpoints = {
    vault = {
      endpoint_name    = "pe-kv-alef-bg-prod"
      connection_name  = "keyvault-connection"
      subresource_name = "vault"

      dns_zone_group = {
        group_name  = "kv-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.kv.id
      }
    }
  }

  tags = merge(local.tags, {
    Component = "private-endpoint"
  })
}

