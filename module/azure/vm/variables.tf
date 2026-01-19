variable "storage_account_id" {
  description = "ID of the storage account to use for VM diagnostics"
  type        = string
  default     = null
}
variable "vms" {
  description = "Map of VMs to create with their configurations"
  type = map(object({
    size             = string
    disk_size        = number
    os_disk_type     = optional(string, "Standard_LRS")
    os_disk_caching  = optional(string, "ReadWrite")
    enable_public_ip = optional(bool, false)
    public_ip_name   = optional(string, null)
    custom_data      = optional(string, null)
    custom_image_id  = optional(string, null)
    compute_gallery_image = optional(object({
      gallery_name = string
      image_name   = string
      version      = string
    }), null)
    source_image_reference = optional(object({
      publisher = string
      offer     = string
      sku       = string
      version   = string
      }), {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-focal"
      sku       = "20_04-lts"
      version   = "latest"
    })
    image_plan = optional(object({
      name      = string
      product   = string
      publisher = string
    }), null)
    enable_sentinelone = optional(bool, true)
    secure_boot_enabled = optional(bool, null)
    vtpm_enabled = optional(bool, null)
    enable_system_assigned_identity = optional(bool, false)
    user_assigned_identity_ids = optional(list(string), null)
    vm_agent_platform_updates_enabled = optional(bool, null)
    patch_mode = optional(string, "AutomaticByPlatform")
    bypass_platform_safety_checks_on_user_schedule_enabled = optional(bool, true)
  }))

  validation {
    condition = alltrue([
      for k, v in var.vms : can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]*[a-zA-Z0-9]$", k))
    ])
    error_message = "VM names must be alphanumeric and can contain hyphens, but cannot start or end with a hyphen."
  }

  validation {
    condition = alltrue([
      for k, v in var.vms : v.disk_size >= 30 && v.disk_size <= 32767
    ])
    error_message = "Disk size must be between 30 and 32767 GB."
  }
}


variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for the resources"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet to attach VMs to"
  type        = string
}

variable "admin_user" {
  description = "Administrator username for the VMs"
  type        = string
  default     = "azureuser"
}

variable "admin_pass" {
  description = "Administrator password for the VMs"
  type        = string
  sensitive   = true
  default     = null
}

# Key Vault Integration
variable "key_vault_id" {
  description = "ID of the Key Vault to retrieve credentials from"
  type        = string
  default     = null
}

variable "admin_password_secret_name" {
  description = "Name of the secret in Key Vault containing the admin password"
  type        = string
  default     = "vm-admin-password"
}

variable "use_key_vault_credentials" {
  description = "Whether to use Key Vault for VM credentials"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "enable_boot_diagnostics" {
  description = "Enable boot diagnostics for VMs"
  type        = bool
  default     = true
}

variable "boot_diagnostics_storage_account" {
  description = "Storage account for boot diagnostics (optional)"
  type        = string
  default     = null
}

# Backup Configuration
variable "enable_backup" {
  description = "Enable backup for VMs"
  type        = bool
  default     = false
}

variable "backup_vault_id" {
  description = "ID of the backup vault to use for VM backups"
  type        = string
  default     = null
}

variable "backup_vault_name" {
  description = "Name of the backup vault to use for VM backups"
  type        = string
  default     = null
}

variable "backup_policy_id" {
  description = "ID of the backup policy to use for VM backups"
  type        = string
  default     = null
}

variable "snapshot_resource_group_name" {
  description = "Resource group name for VM snapshots"
  type        = string
  default     = null
}

# Compute Gallery Configuration
variable "compute_gallery_resource_group_name" {
  description = "Resource group name where the compute gallery is located"
  type        = string
  default     = null
}

# Diagnostic Settings Configuration
variable "enable_diagnostics" {
  description = "Enable diagnostic settings for VMs"
  type        = bool
  default     = true
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID for VM diagnostics"
  type        = string
  default     = null
}

variable "encryption_at_host_enabled" {
  type    = bool
  default = false
}

# variable "bypass_platform_safety_checks_on_user_schedule_enabled" {
#   description = "Whether to bypass platform safety checks on user-scheduled maintenance for VMs"
#   type        = bool
#   default     = true
# }

# SentinelOne Configuration
variable "enable_sentinelone" {
  description = "Enable SentinelOne extension for VMs"
  type        = bool
  default     = false
}

variable "sentinelone_site_token" {
  description = "SentinelOne site token"
  type        = string
  sensitive   = true
  default     = null
}

variable "sentinelone_console_api_token" {
  description = "SentinelOne console API token"
  type        = string
  sensitive   = true
  default     = null
}

variable "sentinelone_type_handler_version" {
  description = "SentinelOne extension type handler version"
  type        = string
  default     = "1.0"
}

variable "sentinelone_agent_version" {
  description = "SentinelOne agent version to install"
  type        = string
  default     = "25.2.2.14"
}

# NSG Configuration
variable "enable_nsg" {
  description = "Enable NSG for VMs"
  type        = bool
  default     = true
}

variable "nsg_rules" {
  description = "List of NSG rules to apply to VMs"
  type = list(object({
    name                       = string
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = optional(string, null)
    source_address_prefixes    = optional(list(string), null)
    destination_address_prefix = string
  }))
  default = [
    {
      name                       = "AllowSSH"
      priority                   = 1000
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = "*"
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
      source_address_prefix      = "*"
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
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  ]
}

variable "nsg_rule_overrides" {
  description = "Map of VM names to rule-specific overrides. Format: { vm_name = { rule_name = { protocol = \"...\", source_address_prefix = \"...\", source_address_prefixes = [...] } } }"
  type = map(map(object({
    protocol                = optional(string)
    source_address_prefix   = optional(string)
    source_address_prefixes = optional(list(string))
  })))
  default     = {}
}

variable "cross_subscription_image_ids" {
  description = "Optional map of VM names to shared image IDs for cross-subscription images"
  type        = map(string)
  default     = {}
}

# Alert Configuration
variable "enable_alerts" {
  description = "Enable monitoring alerts for VMs"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for VM alerts"
  type = object({
    cpu_critical = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    cpu_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    memory_critical = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    memory_warning = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    disk_iops_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    not_responding = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    application_failure = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    unexpected_shutdown = optional(object({
      enabled   = bool
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}