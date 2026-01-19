# Azure Route Table Association Module Variables

variable "subnet_id" {
  description = "ID of the subnet to associate with the route table"
  type        = string
}

variable "route_table_id" {
  description = "ID of the route table to associate with the subnet"
  type        = string
}

variable "create_association" {
  description = "Whether to create the route table association. Set to false if the association is managed outside Terraform."
  type        = bool
  default     = true
}