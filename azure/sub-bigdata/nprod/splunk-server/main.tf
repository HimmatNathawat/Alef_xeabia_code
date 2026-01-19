locals {
  tags = {
    Purpose     = "splunk-server-bigdata-nonprod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# VM Configuration - Define all VMs here and pass to module
locals {
  vm_configurations = {
    "splunk-server-bg-nprod" = {
      size                            = "Standard_F4s_v2" # vCPUs: 4, RAM: 8 GB
      disk_size                       = 200
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
      enable_system_assigned_identity = true
    }
  }
}

# -----------------------
# Existing Infra
# -----------------------
data "azurerm_resource_group" "rg_bg_nprod" {
  name = "rg-bg-nprod"
}

data "azurerm_resource_group" "rg_nprd" {
  name     = "rg-nprd"
  provider = azurerm.sub_nprd
}

data "azurerm_virtual_network" "vnet_bg_nprod" {
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_bg_nprod.name
}

data "azurerm_subnet" "subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_nprod.name
  resource_group_name  = data.azurerm_resource_group.rg_bg_nprod.name
}

# Key Vault for VM credentials
data "azurerm_key_vault" "vm_credentials" {
  name                = "kv-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_bg_nprod.name
}

data "azurerm_key_vault" "sentinelone" {
  name                = "kv-nprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  provider            = azurerm.sub_nprd
}

# Compute Gallery Resource Group
# Existing Resource Group
data "azurerm_resource_group" "compute_gallery_rg" {
  name     = "rg-nprd"
  provider = azurerm.sub_nprd
}

data "azurerm_shared_image_version" "ci_image_version" {
  name                = "0.0.1"
  image_name          = "Img-Ubuntu_CIShardened"
  gallery_name        = "ImgGallery"
  resource_group_name = data.azurerm_resource_group.compute_gallery_rg.name
  provider            = azurerm.sub_nprd
}

# Existing Log Analytics Workspace (from another subscription)
data "azurerm_log_analytics_workspace" "existing" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.sub_conn
}

# ------------------------------------------------------------
# SentinelOne Tokens from Key Vault
# ------------------------------------------------------------
data "azurerm_key_vault_secret" "sentinelone_site_token" {
  name         = "sentinelone-site-token"
  key_vault_id = data.azurerm_key_vault.sentinelone.id
  provider     = azurerm.sub_nprd
}

data "azurerm_key_vault_secret" "sentinelone_console_api_token" {
  name         = "sentinelone-console-api-token"
  key_vault_id = data.azurerm_key_vault.sentinelone.id
  provider     = azurerm.sub_nprd
}

# -----------------------
# Linux VM Module 
# -----------------------
module "linux_vms" {
  source                     = "../../../../module/azure/vm"
  resource_group_name        = data.azurerm_resource_group.rg_bg_nprod.name
  location                   = "uaenorth"
  subnet_id                  = data.azurerm_subnet.subnet.id
  vms                        = local.vm_configurations
  encryption_at_host_enabled = true

  # Key Vault Integration for credentials
  use_key_vault_credentials  = true
  key_vault_id               = data.azurerm_key_vault.vm_credentials.id
  admin_password_secret_name = "vm-admin-password"

  # Compute Gallery Configuration
  compute_gallery_resource_group_name = data.azurerm_resource_group.compute_gallery_rg.name

  # Pass cross-subscription image ID from shared gallery
  cross_subscription_image_ids = {
    "splunk-server-bg-nprod" = data.azurerm_shared_image_version.ci_image_version.id
  }


  # Backup Configuration - Disabled
  enable_backup = false

  # Diagnostic Settings
  enable_diagnostics         = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.existing.id

  # SentinelOne Configuration
  enable_sentinelone               = true
  sentinelone_site_token           = data.azurerm_key_vault_secret.sentinelone_site_token.value
  sentinelone_console_api_token    = data.azurerm_key_vault_secret.sentinelone_console_api_token.value
  sentinelone_type_handler_version = "1.0"
  sentinelone_agent_version        = "25.2.2.14"

  # NSG Configuration
  enable_nsg = true
  nsg_rules  = []
  tags       = local.tags
}

# ------------------------------------------------------------
# Key Vault Access for VM Managed Identity
# ------------------------------------------------------------
# Grant the VM's system-assigned managed identity access to Key Vault
resource "azurerm_role_assignment" "vm_keyvault_access" {
  scope                = data.azurerm_key_vault.vm_credentials.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.linux_vms.vm_principal_ids["splunk-server-bg-nprod"]
}