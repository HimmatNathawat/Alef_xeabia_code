# DNS Module Variables

variable "resource_group_name" {
  description = "Name of the resource group for DNS zones"
  type        = string
}

variable "vnet_link_resource_group_name" {
  description = "Name of the resource group for VNet links (optional, defaults to resource_group_name)"
  type        = string
  default     = ""
}

variable "vnet_id" {
  description = "ID of the virtual network to link DNS zones to (optional, use vnet_links for multiple VNets)"
  type        = string
  default     = null
}

variable "dns_zones" {
  description = "Map of DNS zones configuration"
  type = map(object({
    zone_name = string
    link_name = string
  }))
  default = {}
}

variable "vnet_links" {
  description = "Map of VNet links configuration"
  type = map(object({
    vnet_id = string
    link_name = string
    registration_enabled = optional(bool, false)
  }))
  default = {}
}

variable "tags" {
  description = "Tags to apply to the DNS resources"
  type        = map(string)
  default     = {}
}
