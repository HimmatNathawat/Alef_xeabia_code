# VNet Peering Module Variables

variable "peerings" {
  description = "Map of VNet peerings configuration"
  type = map(object({
    peering_name                = string
    resource_group_name         = string
    virtual_network_name        = string
    remote_virtual_network_id   = string
    allow_virtual_network_access = bool
    allow_forwarded_traffic     = bool
  }))
  default = {}
}
