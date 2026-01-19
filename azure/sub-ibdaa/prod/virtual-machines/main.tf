locals {
  tags = {
    Purpose     = "prod-vm-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# VM Configuration - Define all VMs here and pass to module
locals {
  vm_configurations = {

   "jenkins" = {
    size       = "Standard_D4s_v3"  # was D4s_v2; newer gen, 4/16
    disk_size  = 100                # Consider 512 and **add data disk** for workspace/cache
    enable_system_assigned_identity = true
    compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.2" }
  }

    "loadrunner" = {
      size                  = "Standard_D4s_v3" # 4 vCPU, 16 GB RAM
      disk_size             = 100
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.2" }
    }

    "jmeter1" = {
      size                  = "Standard_D4s_v3" # 4 vCPU, 16 GB RAM
      disk_size             = 50
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.2" }
    }

    "jmeter2" = {
      size                  = "Standard_D4s_v3" # 4 vCPU, 16 GB RAM
      disk_size             = 50
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.2" }
    }




  }
}

# -----------------------
# Existing Infra
# -----------------------
data "azurerm_resource_group" "rg" {
  name = "rg-ibdaa-prod"
}

data "azurerm_resource_group" "nprd" {
  name     = "rg-nprd"
  provider = azurerm.nprd
}

data "azurerm_virtual_network" "vnet" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = data.azurerm_resource_group.rg.name
}

data "azurerm_subnet" "subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_resource_group.rg.name
}

# Key Vault for VM credentials
data "azurerm_key_vault" "vm_credentials" {
  name                = "kv-ibdaa-prod"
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
  name                = "0.0.2"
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

data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.connectivity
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
  encryption_at_host_enabled = false

  # Key Vault Integration for credentials
  use_key_vault_credentials  = true
  key_vault_id               = data.azurerm_key_vault.vm_credentials.id
  admin_password_secret_name = "vm-admin-password"

  # Compute Gallery Configuration
  compute_gallery_resource_group_name = data.azurerm_resource_group.compute_gallery_rg.name

  # Pass cross-subscription image ID from shared gallery
  cross_subscription_image_ids = {
    "jenkins"      = data.azurerm_shared_image_version.ci_image_version.id
    "loadrunner"   = data.azurerm_shared_image_version.ci_image_version.id
    "jmeter1"      = data.azurerm_shared_image_version.ci_image_version.id
    "jmeter2"      = data.azurerm_shared_image_version.ci_image_version.id
  }


  # Backup Configuration - Disabled
  enable_backup = false

  # Diagnostic Settings
  enable_diagnostics         = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.existing.id
    # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id
  alerts = {
    cpu_critical    = { enabled = true, threshold = 95, severity = 1 }
    cpu_high        = { enabled = true, threshold = 80, severity = 2 }
    memory_critical = { enabled = true, threshold = 95, severity = 1 }
    memory_warning  = { enabled = true, threshold = 85, severity = 2 }
    disk_iops_high  = { enabled = true, threshold = 1000, severity = 1 }
    not_responding  = { enabled = true, severity = 1, threshold = 0.5 }
    # application_failure removed from module alerts; block retained for compatibility but has no effect
    unexpected_shutdown = { enabled = true, severity = 1 }
  }

 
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
      source_address_prefixes    = ["10.202.0.0/21", "10.209.0.0/21"]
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
      source_address_prefixes    = ["10.202.0.0/21", "10.209.0.0/21"]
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
      source_address_prefixes    = ["10.202.0.0/21", "10.209.0.0/21"]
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
      source_address_prefixes    = ["10.202.0.0/21", "10.209.0.0/21"]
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
      source_address_prefixes    = ["10.202.0.0/21", "10.209.0.0/21"]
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
    "jenkins" = {
      "AllowJenkins" = {
        protocol                = "*"
        source_address_prefix   = null
        source_address_prefixes = ["10.200.8.0/21", "10.212.134.0/23", "10.213.0.0/24", "10.217.0.0/21", "10.202.0.0/21", "10.209.0.0/21"]
      }
      "AllowSSH" = {
        protocol                = "Tcp"
        source_address_prefix   = null
        source_address_prefixes = ["10.212.134.0/23", "10.202.0.0/21", "10.209.0.0/21"]
      }
    }
    "loadrunner" = {
      "AllowJenkins" = {
        protocol                = "Tcp"
        source_address_prefix   = null
        source_address_prefixes = ["10.200.0.0/21", "10.200.8.0/21", "10.202.0.0/21", "10.209.0.0/21"]
      }
    }
  }

  tags = local.tags
}
