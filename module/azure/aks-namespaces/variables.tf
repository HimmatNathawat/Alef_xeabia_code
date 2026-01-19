variable "create_custom_namespaces" {
  type        = bool
  default     = false
  description = "do you want to create custom namespaces"
}

variable "managed_namespaces" {
  type        = list(string)
  default     = []
  description = "list of the namespaces that are required to be created"
}