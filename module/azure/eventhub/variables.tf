#-----------------------------
# Basic Variables
#-----------------------------
variable "location" {
  description = "Azure region where resources will be created"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the Resource Group"
  type        = string
}

variable "namespace_name" {
  description = "Event Hub Namespace name"
  type        = string
}

variable "eventhub_name" {
  description = "Event Hub entity name"
  type        = string
}

variable "consumer_group_name" {
  description = "Consumer Group name"
  type        = string
}

variable "tags" {
  description = "Tags map"
  type        = map(string)
  default     = {}
}

#-----------------------------
# Networking Variables
#-----------------------------
variable "vnet_subnet_id" {
  description = "Subnet ID where the Event Hub Private Endpoint will be created"
  type        = string
}

variable "vnet_id" {
  description = "Virtual Network ID where the DNS Link will be created"
  type        = string
}

variable "vnet_link_resource_group_name" {
  description = "Resource Group name where the Private DNS Zone is located (cross-subscription allowed)"
  type        = string
}

#-----------------------------
# DNS Zone Variables
#-----------------------------
variable "dns_zone_id" {
  description = "Private DNS Zone ID for Event Hub (privatelink.servicebus.windows.net)"
  type        = string
  default     = ""
}
