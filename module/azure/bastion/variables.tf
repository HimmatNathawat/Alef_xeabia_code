variable "bastion_name" {
  description = "Name of the Bastion host"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region where the resource should be deployed"
  type        = string
}

variable "create_subnet" {
  description = "Whether to create a new subnet for the Bastion host"
  type        = bool
  default     = true
}

variable "virtual_network_name" {
  description = "Name of the virtual network where the Bastion subnet will be created"
  type        = string
  default     = ""
}

variable "subnet_cidr" {
  description = "Address prefix for the Bastion subnet"
  type        = string
  default     = "10.0.1.0/26"
}

variable "subnet_id" {
  description = "Existing subnet ID for the Bastion host. Required if create_subnet is false"
  type        = string
  default     = ""
}

variable "public_ip_name" {
  description = "Name of the public IP for the Bastion host"
  type        = string
  default     = ""
}

variable "sku" {
  description = "SKU of the Bastion host. Accepted values are Basic and Standard and Premium"
  type        = string
  default     = "Standard"
  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.sku)
    error_message = "The SKU value must be either Basic, Standard or Premium."
  }
}

variable "copy_paste_enabled" {
  description = "Is copy/paste enabled for the Bastion host"
  type        = bool
  default     = true
}

variable "file_copy_enabled" {
  description = "Is file copy enabled for the Bastion host. Available with Premium SKU only"
  type        = bool
  default     = true
}

variable "shareable_link_enabled" {
  description = "Is shareable link enabled for the Bastion host. Only available with Premium SKU"
  type        = bool
  default     = false
}

variable "tunneling_enabled" {
  description = "Is tunneling enabled for the Bastion host. Only available with Premium SKU"
  type        = bool
  default     = false
}

variable "scale_units" {
  description = "The number of scale units with which to provision the Bastion Host. Minimum of 2, maximum of 50"
  type        = number
  default     = 2
}

variable "tags" {
  description = "Map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}
