variable "storage_account_id" {
  description = "ID of the storage account"
  type        = string
  default     = null
}
variable "name" {
  description = "The name of the Redis Cache instance"
  type        = string
}

variable "location" {
  description = "Azure region for Redis"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "sku_name" {
  description = "SKU name for Redis (Basic, Standard, Premium)"
  type        = string
  default     = "Premium"
}

variable "capacity" {
  description = "The size of the Redis Cache (0-6). For Premium P1 = 1"
  type        = number
  default     = 1
}

variable "family" {
  description = "SKU family (C for Basic/Standard, P for Premium)"
  type        = string
  default     = "P"
}

variable "non_ssl_port_enabled" {
  description = "Enable the non-SSL port (true/false)"
  type        = bool
  default     = false
}

variable "minimum_tls_version" {
  description = "The minimum TLS version (e.g., 1.2)"
  type        = string
  default     = "1.2"
}

variable "public_network_access_enabled" {
  description = "Enable or disable public network access for Redis (true/false)"
  type        = bool
  default     = false
}

variable "shard_count" {
  description = "The number of shards to create on a Premium Cluster Cache"
  type        = number
  default     = 0
}

variable "replicas_per_master" {
  description = "The number of replicas to create per master"
  type        = number
  default     = 1
}

variable "zones" {
  description = "List of Availability Zones for the Redis Cache"
  type        = list(string)
  default     = []
}

variable "maxmemory_reserved" {
  description = "Reserved memory for non-cache operations (MB)"
  type        = number
  default     = 50
}

variable "maxmemory_delta" {
  description = "Additional memory allowed (MB)"
  type        = number
  default     = 50
}

variable "maxmemory_policy" {
  description = "Redis eviction policy"
  type        = string
  default     = "volatile-lru"
}

variable "identity_type" {
  description = "Type of Managed Identity (SystemAssigned, UserAssigned, or None)"
  type        = string
  default     = "None"
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to all resources."
  default     = {}
}

# Alert Configuration
variable "enable_alerts" {
  description = "Enable monitoring alerts for Redis"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for Redis alerts"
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
    memory_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    connected_clients_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    evicted_keys = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    cache_miss_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    server_load_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    cache_latency = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}