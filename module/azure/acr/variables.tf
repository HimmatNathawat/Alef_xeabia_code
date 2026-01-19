# ACR Module Variables

# Basic Configuration
variable "registry_name" {
  description = "Name of the Azure Container Registry"
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9]+$", var.registry_name)) && length(var.registry_name) >= 5 && length(var.registry_name) <= 50
    error_message = "Registry name must be 5-50 characters long and contain only alphanumeric characters."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group where the ACR will be created"
  type        = string
}

variable "location" {
  description = "Azure region where the ACR will be created"
  type        = string
}

variable "sku" {
  description = "SKU for the Azure Container Registry"
  type        = string
  default     = "Premium"
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "SKU must be one of: Basic, Standard, Premium."
  }
}

variable "admin_enabled" {
  description = "Enable admin user for the ACR"
  type        = bool
  default     = false
}

# Network Configuration
variable "public_network_access_enabled" {
  description = "Enable public network access for the ACR"
  type        = bool
  default     = false
}

# Encryption Configuration removed - not supported in current Azure provider version

# Identity Configuration
variable "identity_type" {
  description = "Type of identity for the ACR"
  type        = string
  default     = "SystemAssigned"
  validation {
    condition     = contains(["SystemAssigned", "UserAssigned", "SystemAssigned, UserAssigned"], var.identity_type)
    error_message = "Identity type must be one of: SystemAssigned, UserAssigned, SystemAssigned, UserAssigned."
  }
}

# Georeplications (Premium SKU only)
variable "georeplications" {
  description = "List of georeplications for the ACR (Premium SKU only)"
  type = list(object({
    location                  = string
    zone_redundancy_enabled  = bool
    regional_endpoint_enabled = bool
  }))
  default = []
}

# Network Rule Set (Premium SKU only) - COMMENTED OUT DUE TO SERVICE ENDPOINT ISSUE
# variable "network_rule_set" {
#   description = "Network rule set for the ACR (Premium SKU only)"
#   type = object({
#     default_action = string
#     ip_rules = list(object({
#       action   = string
#       ip_range = string
#     }))
#     virtual_networks = list(object({
#       action    = string
#       subnet_id = string
#     }))
#   })
#   default = null
# }

# Retention and Trust Policies removed - these are separate resources, not supported within ACR resource

# Scope Maps and Tokens removed - these are separate resources, not supported within ACR resource

# Private Endpoint Configuration removed - use module/azure/private-endpoint instead

# Lifecycle configuration is hardcoded to prevent_destroy = true

# Key Vault Integration
variable "enable_key_vault_integration" {
  description = "Enable Key Vault integration for ACR credential management"
  type        = bool
  default     = false
}

variable "key_vault_id" {
  description = "ID of the Key Vault to integrate with ACR"
  type        = string
  default     = ""
}

variable "key_vault_secret_name" {
  description = "Name of the secret in Key Vault for ACR admin password"
  type        = string
  default     = "acr-admin-password"
}

# Tags
variable "tags" {
  description = "Tags to apply to the ACR"
  type        = map(string)
  default     = {}
}

# Alert Configuration
variable "enable_alerts" {
  description = "Enable monitoring alerts for ACR"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for ACR alerts"
  type = object({
    storage_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}