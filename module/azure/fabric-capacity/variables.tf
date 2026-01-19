# ----------------------------------------------------------------------
# Deployment Metadata
# ----------------------------------------------------------------------

variable "deployment_name" {
  description = "The name for the ARM template deployment."
  type        = string
}

variable "deployment_mode" {
  description = "Specifies the mode of deployment: Incremental or Complete."
  type        = string
  default     = "Incremental"
}

variable "template_schema" {
  description = "Schema URL for the ARM deployment template."
  type        = string
  default     = "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#"
}

variable "content_version" {
  description = "Version number for the ARM template content."
  type        = string
  default     = "1.0.0.0"
}

# ----------------------------------------------------------------------
# Azure Resource Information
# ----------------------------------------------------------------------

variable "resource_group_name" {
  description = "Name of the resource group in which the Fabric capacity will be deployed."
  type        = string
}

variable "resource_type" {
  description = "The type of resource to deploy in the ARM template."
  type        = string
  default     = "Microsoft.Fabric/capacities"
}

variable "api_version" {
  description = "API version for the Microsoft.Fabric resource."
  type        = string
  default     = "2023-11-01"
}

variable "fabric_capacity_name" {
  description = "Name of the Fabric capacity resource."
  type        = string
}

variable "location" {
  description = "Azure region where the Fabric capacity resource will be created."
  type        = string
}

# ----------------------------------------------------------------------
# SKU Configuration
# ----------------------------------------------------------------------

variable "sku_name" {
  description = "Name of the Fabric SKU. Example: F2, F4, F8, F16."
  type        = string
}

variable "sku_tier" {
  description = "Tier of the Fabric SKU (usually 'Fabric')."
  type        = string
  default     = "Fabric"
}

# ----------------------------------------------------------------------
# Administration
# ----------------------------------------------------------------------

variable "admin_emails" {
  description = "List of administrator email addresses for Fabric capacity administration."
  type        = list(string)
}

# ----------------------------------------------------------------------
# Tags
# ----------------------------------------------------------------------

variable "tags" {
  description = "Map of tags to assign to the Fabric capacity resource."
  type        = map(string)
}
