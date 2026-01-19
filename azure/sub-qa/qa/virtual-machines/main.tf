locals {
  tags = {
    Purpose     = "qa-vm-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "qa"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# VM Configuration - Define all VMs here and pass to module
locals {
  vm_configurations = {
    "jmeter2" = {
      size                  = "Standard_D8s_v5" # was F4s_v2 (8 GiB). Need 16 GiB like t2.xlarge
      disk_size             = 128
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
      enable_public_ip      = true
      public_ip_name        = "pip-jmeter2-qa"
    }

    "jmeter3" = {
      size                  = "Standard_D8s_v5" # t2.xlarge equivalent  
      disk_size             = 128
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
      enable_public_ip      = true
      public_ip_name        = "pip-jmeter3-qa"
    }

    "jmeter5" = {
      size                  = "Standard_D8s_v5" # t2.xlarge equivalent
      disk_size             = 128
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
      enable_public_ip      = true
      public_ip_name        = "pip-jmeter5-qa"
    }

    "loadtester" = {
      size                     = "Standard_D8s_v5" # was D4s_v2; prefer newer gen
      disk_size                = 128
      compute_gallery_image    = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
      enable_public_ip         = true
      public_ip_name           = "pip-loadtester-qa"
      user_assigned_identity_ids = ["/subscriptions/843c0b86-b0e0-4477-8a7c-e0d4009f8002/resourceGroups/rg-qa/providers/Microsoft.ManagedIdentity/userAssignedIdentities/loadtester-mi"]
    }

    "prometheus-qa-uae" = {
      size                  = "Standard_D4s_v5" # t3.large 2/8 → OK
      disk_size             = 512
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "jmeter6" = {
      size                  = "Standard_D8s_v5" # t3a.large 2/8 → OK
      disk_size             = 128
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
      enable_public_ip      = true
      public_ip_name        = "pip-jmeter6-qa"
    }

    "jmeter7" = {
      size                  = "Standard_D8s_v5" # t3a.large 2/8 → OK
      disk_size             = 128
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
      enable_public_ip      = true
      public_ip_name        = "pip-jmeter7-qa"
    }

    "jmeter8" = {
      size                  = "Standard_D8s_v5" # was F4s_v2; t2.large is 2/8 → B2ms fits better
      disk_size             = 128
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
      enable_public_ip      = true
      public_ip_name        = "pip-jmeter8"
    }

    "k8-jumpbox-spotinst" = {
      size                  = "Standard_D8s_v5" # 2/8 → OK
      disk_size             = 64
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }
  }
}

# -----------------------
# Existing Infra
# -----------------------
data "azurerm_resource_group" "rg" {
  name = "rg-qa"
}

data "azurerm_resource_group" "nprd" {
  name     = "rg-nprd"
  provider = azurerm.nprd
}

data "azurerm_virtual_network" "vnet" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.rg.name
}

data "azurerm_subnet" "subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_resource_group.rg.name
}

# Key Vault for VM credentials
data "azurerm_key_vault" "vm_credentials" {
  name                = "kv-alef-qa"
  resource_group_name = data.azurerm_resource_group.rg.name
}

data "azurerm_key_vault" "sentinelone" {
  name                = "kv-nprod"
  resource_group_name = data.azurerm_resource_group.nprd.name
  provider            = azurerm.nprd
}

# Compute Gallery Resource Group
# Existing Resource Group
data "azurerm_resource_group" "compute_gallery_rg" {
  name     = "rg-nprd"
  provider = azurerm.nprd
}

data "azurerm_shared_image_version" "ci_image_version" {
  name                = "0.0.1"
  image_name          = "Img-Ubuntu_CIShardened"
  gallery_name        = "ImgGallery"
  resource_group_name = data.azurerm_resource_group.compute_gallery_rg.name
  provider            = azurerm.nprd
}

# Existing Log Analytics Workspace (from another subscription)
data "azurerm_log_analytics_workspace" "existing" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.sub_conn
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# ------------------------------------------------------------
# SentinelOne Tokens from Key Vault
# ------------------------------------------------------------
data "azurerm_key_vault_secret" "sentinelone_site_token" {
  name         = "sentinelone-site-token"
  key_vault_id = data.azurerm_key_vault.sentinelone.id
  provider     = azurerm.nprd
}

data "azurerm_key_vault_secret" "sentinelone_console_api_token" {
  name         = "sentinelone-console-api-token"
  key_vault_id = data.azurerm_key_vault.sentinelone.id
  provider     = azurerm.nprd
}

# -----------------------
# Linux VM Module 
# -----------------------
module "linux_vms" {
  source                     = "../../../../module/azure/vm"
  resource_group_name        = data.azurerm_resource_group.rg.name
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
    "jmeter2"             = data.azurerm_shared_image_version.ci_image_version.id
    "jmeter3"             = data.azurerm_shared_image_version.ci_image_version.id
    "jmeter5"             = data.azurerm_shared_image_version.ci_image_version.id
    "loadtester"          = data.azurerm_shared_image_version.ci_image_version.id
    "prometheus-qa-uae"   = data.azurerm_shared_image_version.ci_image_version.id
    "jmeter6"             = data.azurerm_shared_image_version.ci_image_version.id
    "jmeter7"             = data.azurerm_shared_image_version.ci_image_version.id
    "jmeter8"             = data.azurerm_shared_image_version.ci_image_version.id
    "k8-jumpbox-spotinst" = data.azurerm_shared_image_version.ci_image_version.id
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
  nsg_rules = [
    {
      name                       = "AllowSSH"
      priority                   = 1000
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = null
      source_address_prefixes    = ["10.205.0.0/21", "10.206.0.0/21"]
      destination_address_prefix = "*"
    },
    {
      name                       = "AllowHTTPS"
      priority                   = 1001
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "443"
      source_address_prefix      = "10.206.0.0/21"
      destination_address_prefix = "*"
    },
    {
      name                       = "AllowHTTP"
      priority                   = 1002
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "80"
      source_address_prefix      = "10.206.0.0/21"
      destination_address_prefix = "*"
    },
    {
      name                       = "AllowJenkins"
      priority                   = 1003
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "8080"
      source_address_prefix      = "10.206.0.0/21"
      destination_address_prefix = "*"
    },
    {
      name                       = "AllowPrometheus"
      priority                   = 1004
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "9090"
      source_address_prefix      = "10.206.0.0/21"
      destination_address_prefix = "*"
    },
    {
      name                       = "DenyAllInbound"
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  ]

  # NSG Rule Overrides for VMs with different configurations
  nsg_rule_overrides = {
    "k8-jumpbox-spotinst" = {
      "AllowSSH" = {
        protocol                = "Tcp"
        source_address_prefix   = null
        source_address_prefixes = ["10.200.0.0/21", "10.206.0.0/21", "106.215.161.16"]
      }
    }
  }

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id


  alerts = {
    cpu_critical        = { enabled = true, threshold = 95, severity = 1 }
    cpu_high            = { enabled = true, threshold = 80, severity = 2 }
    memory_critical     = { enabled = true, threshold = 95, severity = 1 }
    memory_warning      = { enabled = true, threshold = 85, severity = 2 }
    disk_iops_high      = { enabled = true, threshold = 1000, severity = 1 }
    not_responding      = { enabled = true, severity = 1, threshold = 0.5 }
    # application_failure removed from module alerts; block retained for compatibility but has no effect
    unexpected_shutdown = { enabled = true, severity = 1 }
  }

  tags = local.tags
}

# ------------------------------------------------------------
# Windows VM Configuration (Ready for future Windows VMs)
# ------------------------------------------------------------
locals {
  windows_vm_configurations = {
    # Add Windows VM configurations here when needed
    # Example:
    # "windows-vm-1" = {
    #   size          = "Standard_D2s_v5"
    #   disk_size     = 128
    #   computer_name = "WINVM1"
    #   os_image = {
    #     publisher = "MicrosoftWindowsServer"
    #     offer     = "WindowsServer"
    #     sku       = "2022-datacenter"
    #     version   = "latest"
    #   }
    #   enable_public_ip   = false
    #   enable_sentinelone = true
    #   notes              = "Windows VM description"
    #   tags               = {}
    # }
  }
}

# -----------------------
# Windows VM Module 
# -----------------------
module "windows_vms" {
  source = "../../../../module/azure/windows-vm"

  # Core Config
  resource_group_name = data.azurerm_resource_group.rg.name
  location            = "uaenorth"
  subnet_id           = data.azurerm_subnet.subnet.id
  vms                 = local.windows_vm_configurations

  # Admin credentials
  admin_user                 = "vmadmin"
  admin_pass                 = null
  use_key_vault_credentials  = true
  key_vault_id               = data.azurerm_key_vault.vm_credentials.id
  admin_password_secret_name  = "vm-admin-password"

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
      source_address_prefixes      = ["10.206.0.0/21"]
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
      source_address_prefixes      = ["10.206.0.0/21"]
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
      source_address_prefixes      = ["10.206.0.0/21"]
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
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.existing.id

  # Boot Diagnostics
  enable_boot_diagnostics          = false
  boot_diagnostics_storage_account = null

  # Backup (disabled)
  enable_backup     = false
  backup_vault_name = null
  backup_policy_id  = null

  # SentinelOne Configuration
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

  # Disk Encryption Configuration
  key_vault_uri            = data.azurerm_key_vault.vm_credentials.vault_uri
  key_encryption_algorithm = "RSA-OAEP"
  volume_type              = "All"

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    cpu_critical        = { enabled = true, threshold = 95, severity = 1 }
    cpu_high            = { enabled = true, threshold = 80, severity = 2 }
    memory_critical     = { enabled = true, threshold = 95, severity = 1 }
    memory_warning      = { enabled = true, threshold = 85, severity = 2 }
    disk_iops_high      = { enabled = true, threshold = 1000, severity = 1 }
    not_responding      = { enabled = true, severity = 1, threshold = 1000 }
    application_failure = { enabled = true, severity = 1, threshold = 1000 }
    unexpected_shutdown = { enabled = true, severity = 1 }
  }

  tags = local.tags
}