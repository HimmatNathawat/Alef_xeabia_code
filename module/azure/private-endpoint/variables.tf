# Private Endpoint Module Variables

variable "endpoints" {
  description = "Map of private endpoints configuration"
  type = map(object({
    endpoint_name     = string
    connection_name   = optional(string)
    subresource_name  = string
    dns_zone_group = optional(object({
      group_name   = string
      dns_zone_id  = string
    }), null)
  }))
  default = {}
}

variable "target_resource_id" {
  description = "ID of the target resource to create private endpoint for"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for the private endpoint"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet for private endpoint"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the private endpoint"
  type        = map(string)
  default     = {}
}
