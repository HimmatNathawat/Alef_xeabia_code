# Core
variable "resource_group_name" {
  type        = string
  description = "Resource group name for the service plan."
}

variable "location" {
  type        = string
  description = "Azure region for the service plan."
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to the service plan."
  default     = {}
}

# Service Plan
variable "service_plan_name" {
  type        = string
  description = "Name of the App Service plan."
}

variable "os_type" {
  type        = string
  description = "OS type for the service plan. For azurerm_linux_function_app this must be Linux."

  validation {
    condition     = var.os_type == "Linux"
    error_message = "os_type must be 'Linux' for azurerm_linux_function_app."
  }
}

variable "sku_name" {
  type        = string
  description = "SKU for the App Service plan (e.g., EP1, EP2, P1v3, etc.)."
}
