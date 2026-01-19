# Reference to the shared resource group
data "azurerm_resource_group" "main" {
  name = "global-shared"
}

# Local values for tags
locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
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

# Note: Pusher webhook key will be set manually via Azure Portal

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

# Data source to get Log Analytics workspace ID
# Note: This workspace must be deployed first before Key Vault
data "azurerm_log_analytics_workspace" "global_law" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

# Key Vault Module
# Note: Log Analytics workspace (law-global) must be deployed first
module "global_keyvault" {
  source = "../../../../module/azure/keyvault"
  
  name                = "kv-global-alef"
  location            = "UAE North"
  resource_group_name = data.azurerm_resource_group.main.name
  
  # SKU Configuration
  sku_name = "standard"  # standard or premium
  
  # Security Configuration
  soft_delete_retention_days = 7
  purge_protection_enabled   = true  # true for production
  
  # Access Control - Keep RBAC (cannot change permission model after creation)
  enable_rbac_authorization = true
  
  # Access Policies - Disabled when using RBAC
  access_policies = []
  
  # Network Access - Initially public, change to "Deny" after PE is deployed and tested
  network_acls = {
    default_action = "Allow"  # TODO: Change to "Deny" after PE is working
    bypass         = "AzureServices"
    ip_rules       = []
    virtual_network_subnet_ids = []
  }
  
  # Private Endpoint Configuration - Disabled (using separate PE module instead)
  enable_private_endpoint = false
  private_endpoint_subnet_id = ""
  private_dns_zone_ids = []
  
  # Diagnostic Settings - Enabled with Log Analytics workspace
  enable_diagnostic_settings = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_law.id
  
  # RBAC Configuration
  assign_admin_role    = false
  admin_principal_id   = data.azurerm_client_config.current.object_id
  
  # Tags
  tags = local.tags
}

# # Store Pusher webhook key in Key Vault (value to be set via Azure Portal)
# resource "azurerm_key_vault_secret" "pusher_webhook_key" {
#   name         = "pusher-webhook-key"
#   value        = "PLACEHOLDER_VALUE_TO_BE_SET_VIA_AZURE_PORTAL"  # Will be updated manually
#   key_vault_id = module.global_keyvault.key_vault_id
  
#   depends_on = [module.global_keyvault]
  
#   tags = local.tags

# }
