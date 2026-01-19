locals {
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# VM Configuration - Define all VMs here and pass to module
locals {
  vm_configurations = {

    "ci-wrkr1" = {
      size                            = "Standard_D4s_v5" # was F4s_v2 (8 GiB). Need 16 GiB like t2.xlarge
      disk_size                       = 256
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "ci-wrkr2" = {
      size                            = "Standard_D4s_v5" # t2.xlarge equivalent
      disk_size                       = 128
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "ci-wrkr3" = {
      size                            = "Standard_D4s_v5" # t2.xlarge equivalent
      disk_size                       = 128
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "ci-wrkr4" = {
      size                            = "Standard_D4s_v5" # was D4s_v2; prefer newer gen
      disk_size                       = 256
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "ci-wrkr5" = {
      size                            = "Standard_B2ms" # t3.large 2/8 → OK
      disk_size                       = 128
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "ci-content-sync-worker" = {
      size                            = "Standard_B2ms"   # t3a.large 2/8 → OK
      disk_size                       = 2048              # keep in sync with existing OS disk to avoid resize
      os_disk_type                    = "StandardSSD_LRS" # Explicitly set to StandardSSD_LRS
      secure_boot_enabled             = false             # Prevent changes - keep current state
      vtpm_enabled                    = false             # Prevent changes - keep current state
      enable_system_assigned_identity = true              # Prevent changes - keep SystemAssigned identity
      #vm_agent_platform_updates_enabled = false  # Prevent changes - keep current state
      compute_gallery_image = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "ci-wrkr-java8" = {
      size                            = "Standard_B2ms" # was F4s_v2; t2.large is 2/8 → B2ms fits better
      disk_size                       = 128
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "databricks-jenkins-node" = {
      size                            = "Standard_B2ms" # 2/8 → OK, but Jenkins benefits from more IOPS (add data disk)
      disk_size                       = 128
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "databricks-node-updated-python" = {
      size                            = "Standard_B2ms" # 2/8 → OK
      disk_size                       = 128
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "kafka-jumpbox-spotinst" = {
      size                            = "Standard_B1s" # t2.micro ≈ 1/1 → B1s closer than B2ms
      disk_size                       = 30
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "nexus-nprd-complaince" = {
      size                            = "Standard_D2s_v5" # Nexus benefits from steady CPU/IO; B2ms can throttle
      disk_size                       = 128               # Consider 256+ and a separate data disk (P30/P40 or Premium SSD v2)
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "Pentest-infosec" = {
      size                            = "Standard_D4s_v5"
      patch_mode                      = "ImageDefault"
      disk_size                       = 128
      enable_system_assigned_identity = true
      enable_sentinelone              = false # Disable SentinelOne for pentesting
      
      bypass_platform_safety_checks_on_user_schedule_enabled = false
      source_image_reference = {
        publisher = "kali-linux"
        offer     = "kali"
        sku       = "kali-2025-2"
        version   = "latest"
      }
      image_plan = {
        publisher = "kali-linux"
        product   = "kali"
        name      = "kali-2025-2"
      }
    }

    "prometheus-nprd" = {
      size                            = "Standard_D8s_v5" # was D8s_v3; 8/32 general-purpose newer gen
      disk_size                       = 256               # ADD separate data disk for TSDB (e.g., 512–1024 GiB, Premium SSD v2 if supported)
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "natserver" = {
      size                            = "Standard_D2s_v5" # avoid B-series for NAT; steady perf/throughput
      disk_size                       = 128
      enable_system_assigned_identity = true
      enable_public_ip                = true                                                                                      # Bastion host needs public IP
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" } # bastion comment retained
    }

    "jenkins-live" = {
      size                            = "Standard_D4s_v5" # was D4s_v2; newer gen, 4/16
      disk_size                       = 256               # Consider 512 and **add data disk** for workspace/cache
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "nextcloud-poc-vm" = {
      size                            = "Standard_B2ms" # OK for PoC; for real use, scale disk & add data disk
      disk_size                       = 128
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "sensu-ansible" = {
      size                            = "Standard_B2s" # 2/4 closer than B2ms 2/8 if you want to save
      disk_size                       = 64             # bump from 30; 30 works but tight after updates
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "sensu-ansible-agent" = {
      size                            = "Standard_B2s" # was B1ms (1 vCPU) which under-shoots t3.small (2 vCPU)
      disk_size                       = 30
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }

    "vm-nprd-EMR" = {
      size                            = "Standard_B4ls_v2"
      patch_mode                      = "AutomaticByPlatform"
      disk_size                       = 128
      enable_system_assigned_identity = true
      compute_gallery_image           = { gallery_name = "ImgGallery", image_name = "Img-Ubuntu_CIShardened", version = "0.0.1" }
    }
  }
} # end locals


# -----------------------
# Existing Infra
# -----------------------
data "azurerm_resource_group" "rg" {
  name = "rg-nprd"
}

data "azurerm_virtual_network" "vnet" {
  name                = "vnet-nprd"
  resource_group_name = data.azurerm_resource_group.rg.name
}

data "azurerm_subnet" "subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_resource_group.rg.name
}

# Key Vault for VM credentials
data "azurerm_key_vault" "vm_credentials" {
  name                = "kv-nprod"
  resource_group_name = data.azurerm_resource_group.rg.name
}

# Compute Gallery Resource Group
data "azurerm_resource_group" "compute_gallery_rg" {
  name = "rg-nprd"
}

# Existing Log Analytics Workspace (from another subscription)
data "azurerm_log_analytics_workspace" "existing" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}
# Data sources for SentinelOne secrets from Key Vault
data "azurerm_key_vault_secret" "sentinelone_site_token" {
  name         = "sentinelone-site-token"
  key_vault_id = data.azurerm_key_vault.vm_credentials.id
}

data "azurerm_key_vault_secret" "sentinelone_console_api_token" {
  name         = "sentinelone-console-api-token"
  key_vault_id = data.azurerm_key_vault.vm_credentials.id
}

data "azurerm_storage_account" "nprdsalog" {
  name                = "nprdsalog"
  resource_group_name = data.azurerm_resource_group.rg.name
}

data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.connectivity
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Backup vault removed as requested

# -----------------------
# Linux VM Module 
# -----------------------
module "linux_vms" {
  source              = "../../../../module/azure/vm"
  resource_group_name = data.azurerm_resource_group.rg.name
  location            = "uaenorth"
  subnet_id           = data.azurerm_subnet.subnet.id
  vms                 = local.vm_configurations

  # Key Vault Integration for credentials
  use_key_vault_credentials  = true
  key_vault_id               = data.azurerm_key_vault.vm_credentials.id
  admin_password_secret_name = "vm-admin-password"

  # Compute Gallery Configuration
  compute_gallery_resource_group_name = data.azurerm_resource_group.compute_gallery_rg.name

  # Backup Configuration - Disabled
  enable_backup = false

  # Diagnostic Settings
  enable_diagnostics               = true
  storage_account_id               = data.azurerm_storage_account.nprdsalog.id
  enable_boot_diagnostics          = true
  boot_diagnostics_storage_account = data.azurerm_storage_account.nprdsalog.primary_blob_endpoint
  # SentinelOne Configuration
  enable_sentinelone               = true
  sentinelone_site_token           = data.azurerm_key_vault_secret.sentinelone_site_token.value
  sentinelone_console_api_token    = data.azurerm_key_vault_secret.sentinelone_console_api_token.value
  sentinelone_type_handler_version = "1.0"
  sentinelone_agent_version        = "25.2.2.14"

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

  # NSG Configuration
  enable_nsg = true
  nsg_rules = [
    {
      name                   = "AllowAllPorts"
      priority               = 1000
      direction              = "Inbound"
      access                 = "Allow"
      protocol               = "*"
      source_port_range      = "*"
      destination_port_range = "*"
      source_address_prefix  = null
      source_address_prefixes = [
        "172.22.0.0/16",
        "10.9.0.0/16",
        "10.46.0.0/18",
        "10.246.37.0/24",
        "10.212.134.0/24",
        "10.200.0.0/21",
        "10.210.0.0/21",
        "10.206.0.0/21",
        "10.217.0.0/21",
        "10.209.8.0/21",
        "10.205.0.0/21"
      ]
      destination_address_prefix = "*"
    },
    {
      name                   = "DenyAllInbound"
      priority               = 4096
      direction              = "Inbound"
      access                 = "Deny"
      protocol               = "*"
      source_port_range      = "*"
      destination_port_range = "*"
      source_address_prefix  = null
      source_address_prefixes = [
        "0.0.0.0/0"
      ]
      destination_address_prefix = "*"
    }
  ]

  tags = local.tags
}
