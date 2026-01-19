variable "name" {
  description = "Name of the Action Group"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group where the Action Group will be created"
  type        = string
}

variable "short_name" {
  description = "Short name for the Action Group (<= 12 chars)"
  type        = string
}

variable "webhook_receivers" {
  description = "List of webhook receivers"
  type = list(object({
    name                    = string
    service_uri             = string
    use_common_alert_schema = optional(bool, true)
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to the Key Vault"
  type        = map(string)
  default     = {}
}