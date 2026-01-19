variable "subnet_name" {
  description = "The name of the subnet"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "virtual_network_name" {
  description = "The name of the virtual network"
  type        = string
}

variable "address_prefixes" {
  description = "The address prefixes for the subnet"
  type        = list(string)
}

variable "service_endpoints" {
  description = "The service endpoints to enable on the subnet"
  type        = list(string)
  default     = []
}

variable "delegations" {
  description = "The delegations to configure on the subnet"
  type = list(object({
    name = string
    service_delegation = optional(object({
      name    = string
      actions = list(string)
    }))
  }))
  default = []
}
