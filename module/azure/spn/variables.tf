variable "name" {
  description = "Display name of the Azure AD application / SPN"
  type        = string
}

variable "create_secret" {
  description = "Whether to create a new client secret"
  type        = bool
  default     = false
}
