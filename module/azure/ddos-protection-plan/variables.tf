variable "name" {
  description = "The name of the DDoS protection plan"
  type        = string
}

variable "location" {
  description = "The Azure region where the DDoS protection plan will be created"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the DDoS protection plan will be created"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the DDoS protection plan"
  type        = map(string)
  default     = {}
}
