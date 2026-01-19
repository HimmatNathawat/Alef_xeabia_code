# Key Vault Module Variables

variable "name" {
  description = "Name of the Key Vault"
  type        = string
}

variable "location" {
  description = "Azure region for the Key Vault"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name for the Key Vault"
  type        = string
}

variable "enabled_for_disk_encryption" {
  description = "Enable Key Vault for disk encryption"
  type        = bool
  default     = false
}

variable "soft_delete_retention_days" {
  description = "Number of days to retain deleted secrets"
  type        = number
  default     = 7
}

variable "purge_protection_enabled" {
  description = "Enable purge protection"
  type        = bool
  default     = false
}

variable "sku_name" {
  description = "SKU name for the Key Vault (standard or premium)"
  type        = string
  default     = "standard"
  validation {
    condition     = contains(["standard", "premium"], var.sku_name)
    error_message = "SKU name must be either 'standard' or 'premium'."
  }
}

variable "network_acls" {
  description = "Network access control list configuration"
  type = object({
    default_action             = string
    bypass                     = string
    ip_rules                   = list(string)
    virtual_network_subnet_ids = list(string)
  })
  default = null
}

variable "enable_rbac_authorization" {
  description = "Enable RBAC authorization instead of access policies"
  type        = bool
  default     = true
}

variable "access_policies" {
  description = "Access policies for the Key Vault (used when RBAC is disabled)"
  type = list(object({
    tenant_id = string
    object_id = string
    key_permissions = list(string)
    secret_permissions = list(string)
    certificate_permissions = list(string)
    storage_permissions = list(string)
  }))
  default = []
}

variable "enable_diagnostic_settings" {
  description = "Enable diagnostic settings for Key Vault"
  type        = bool
  default     = true
}

variable "storage_account_id" {
  description = "Storage Account ID for diagnostics"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags to apply to the Key Vault"
  type        = map(string)
  default     = {}
}

# Private Endpoint Configuration
variable "enable_private_endpoint" {
  description = "Enable private endpoint for Key Vault"
  type        = bool
  default     = false
}

variable "private_endpoint_subnet_id" {
  description = "Subnet ID for the private endpoint"
  type        = string
  default     = ""
}

variable "private_dns_zone_ids" {
  description = "List of private DNS zone IDs for Key Vault"
  type        = list(string)
  default     = []
}

# RBAC Configuration
variable "assign_admin_role" {
  description = "Whether to assign Key Vault Administrator role to the specified principal"
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Enable or disable public network access for the Key Vault"
  type        = bool
  default     = false
}

variable "admin_principal_id" {
  description = "The principal ID to assign Key Vault Administrator role to (usually current user or service principal)"
  type        = string
  default     = null
}


# Monitoring / Alerts
variable "enable_alerts" {
  description = "Enable creation of Key Vault metric alerts."
  type        = bool
  default     = false
}

variable "alerts" {
  description = "Alert configuration map. Leave empty to use module defaults."
  type        = any
  default     = {}
}

variable "action_group_id" {
  description = "Action group ID used by alerts. Required when enable_alerts is true."
  type        = string
  default     = ""
}