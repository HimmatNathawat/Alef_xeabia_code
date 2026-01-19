# ------------------------------------------------------------
# Common Tags
# ------------------------------------------------------------
locals {
  base_tags = {
    Purpose     = "servers-bigdata-nonprod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# ------------------------------------------------------------
# VM Configurations
# ------------------------------------------------------------
locals {
  vm_configurations = {
    # --------------------------------------------------------
    # BI Gateway NPRD
    # --------------------------------------------------------
    "bi-gateway-nprd" = {
      size          = "Standard_B2as_v2" # 8 vCPUs / 32 GiB RAM
      disk_size     = 128
      computer_name = "BIGATEWAYNPRD"
      os_image = {
        publisher = "MicrosoftWindowsServer"
        offer     = "WindowsServer"
        sku       = "2022-datacenter"
        version   = "latest"
      }
      enable_public_ip   = false
      enable_sentinelone = true
      notes              = "BI Gateway NPRD - Connects Power BI with Redshift, Fabric, and MySQL NPRD"

      tags = merge(local.base_tags, {
        Purpose = "To connect with Redshift/Fabric and MySQL NPRD from Power BI"
      })
    },

    # --------------------------------------------------------
    # Tableau Bridge NPRD
    # --------------------------------------------------------
    "tableau-bridge-nprd" = {
      size          = "Standard_B2as_v2"
      disk_size     = 128
      computer_name = "TABLEAUBRDIGENPRD"
      os_image = {
        publisher = "MicrosoftWindowsServer"
        offer     = "WindowsServer"
        sku       = "2022-datacenter"
        version   = "latest"
      }
      enable_public_ip   = false
      enable_sentinelone = true
      notes              = "Tableau Bridge NPRD - Connects Tableau Cloud with MySQL NPRD"

      tags = merge(local.base_tags, {
        Purpose = "To connect with MySQL NPRD from Tableau Cloud"
      })
    }
  }
}

# ------------------------------------------------------------
# Data Sources (Existing Infra)
# ------------------------------------------------------------
data "azurerm_resource_group" "rg" {
  name = "rg-bg-nprod"
}

data "azurerm_resource_group" "nprd" {
  name     = "rg-nprd"
  provider = azurerm.sub_nprd
}

data "azurerm_virtual_network" "vnet" {
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg.name
}

data "azurerm_subnet" "subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_resource_group.rg.name
}

data "azurerm_key_vault" "vm_credentials" {
  name                = "kv-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg.name
}

data "azurerm_key_vault" "sentinelone" {
  name                = "kv-nprod"
  resource_group_name = data.azurerm_resource_group.nprd.name
  provider            = azurerm.sub_nprd
}

data "azurerm_log_analytics_workspace" "law" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.global_shared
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

# ------------------------------------------------------------
# Windows VM Module Call
# ------------------------------------------------------------
module "windows_vms" {
  source = "../../../../module/azure/windows-vm"

  # Core Config
  resource_group_name = data.azurerm_resource_group.rg.name
  location            = data.azurerm_resource_group.rg.location
  subnet_id           = data.azurerm_subnet.subnet.id
  vms                 = local.vm_configurations

  # Admin credentials
  admin_user                 = "vmadmin"
  admin_pass                 = null
  use_key_vault_credentials  = true
  key_vault_id               = data.azurerm_key_vault.vm_credentials.id
  admin_password_secret_name = "vm-admin-password"

  # NSG
  enable_nsg = true
  nsg_rules = [
    {
      name                         = "AllowRDP"
      priority                     = 1000
      direction                    = "Inbound"
      access                       = "Allow"
      protocol                     = "Tcp"
      source_port_range            = "*"
      destination_port_range       = "3389"
      source_address_prefixes      = ["10.210.0.0/21", "10.200.0.0/21"]
      destination_address_prefixes = ["0.0.0.0/0"]
    },
    {
      name                         = "AllowHTTPS"
      priority                     = 1001
      direction                    = "Inbound"
      access                       = "Allow"
      protocol                     = "Tcp"
      source_port_range            = "*"
      destination_port_range       = "443"
      source_address_prefixes      = ["10.210.0.0/21"]
      destination_address_prefixes = ["0.0.0.0/0"]
    },
    {
      name                         = "AllowHTTP"
      priority                     = 1002
      direction                    = "Inbound"
      access                       = "Allow"
      protocol                     = "Tcp"
      source_port_range            = "*"
      destination_port_range       = "80"
      source_address_prefixes      = ["10.210.0.0/21"]
      destination_address_prefixes = ["0.0.0.0/0"]
    },
    {
      name                         = "DenyAllInbound"
      priority                     = 4096
      direction                    = "Inbound"
      access                       = "Deny"
      protocol                     = "*"
      source_port_range            = "*"
      destination_port_range       = "*"
      source_address_prefixes      = ["0.0.0.0/0"]
      destination_address_prefixes = ["0.0.0.0/0"]
    }
  ]

  # IP configuration
  private_ip_address_allocation = "Dynamic"
  pip_allocation_method         = "Static"
  pip_sku                       = "Standard"

  # Diagnostics
  enable_diagnostics         = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law.id

  # Boot Diagnostics
  enable_boot_diagnostics          = false
  boot_diagnostics_storage_account = null

  # Backup (disabled)
  enable_backup     = false
  backup_vault_name = null
  backup_policy_id  = null

  # ------------------------------------------------------------
  # SentinelOne Configuration (ENABLED)
  # ------------------------------------------------------------
  enable_sentinelone                     = true
  sentinelone_extension_name             = "WindowsExtension"
  sentinelone_publisher                  = "SentinelOne.WindowsExtension"
  sentinelone_type                       = "WindowsExtension"
  sentinelone_type_handler_version       = "1.4"
  sentinelone_auto_upgrade_minor_version = false
  sentinelone_timeout_create             = "60m"
  sentinelone_timeout_delete             = "120m"
  sentinelone_provision_command          = "echo 'SentinelOne Installed'"
  sentinelone_site_token                 = data.azurerm_key_vault_secret.sentinelone_site_token.value
  sentinelone_console_api_token          = data.azurerm_key_vault_secret.sentinelone_console_api_token.value
  sentinelone_agent_version              = "23.2.3.358"

  # ------------------------------------------------------------
  # Disk Encryption Configuration
  # ------------------------------------------------------------
  key_vault_uri            = data.azurerm_key_vault.vm_credentials.vault_uri
  key_encryption_algorithm = "RSA-OAEP"
  volume_type              = "All"

  # Common Tags
  tags = local.base_tags
}
