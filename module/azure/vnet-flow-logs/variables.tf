variable "regions" {
  description = "List of regions to ensure Network Watcher exists"
  type        = list(string)
}

variable "network_watcher_resource_group" {
  description = "Resource group name where Network Watchers reside"
  type        = string
}

variable "vnet_ids" {
  description = "Map of VNet name to VNet resource ID"
  type        = map(string)
}

variable "vnet_region_map" {
  description = "Map of VNet name to its region (must be in regions list)"
  type        = map(string)
}

variable "storage_account_id" {
  description = "Storage account ID to write flow logs"
  type        = string
}

variable "retention_days" {
  description = "Retention days for flow logs (0 to disable)"
  type        = number
  default     = 30
}

variable "traffic_analytics_enabled" {
  description = "Enable Traffic Analytics to LAW"
  type        = bool
  default     = true
}

variable "law_workspace_id" {
  description = "LAW customer/workspace ID"
  type        = string
}

variable "law_workspace_region" {
  description = "LAW region (for Traffic Analytics)"
  type        = string
}

variable "law_workspace_resource_id" {
  description = "LAW resource ID"
  type        = string
}

variable "traffic_analytics_interval_minutes" {
  description = "Traffic Analytics interval in minutes (10, 60)"
  type        = number
  default     = 10
}

variable "tags" {
  description = "Tags to apply to the resource"
  type        = map(string)
  default     = {}
}