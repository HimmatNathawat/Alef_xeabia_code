variable "resource_group_name" {
  description = "Resource group name where Databricks will be deployed"
  type        = string
}

variable "location" {
  description = "Azure region for deployment"
  type        = string
}

variable "databricks_workspace_name" {
  description = "Name of the Databricks workspace"
  type        = string
}

variable "sku" {
  description = "Databricks SKU tier (Standard / Premium / Enterprise)"
  type        = string
  default     = "premium"
}

variable "no_public_ip" {
  description = "If true, Databricks clusters will not have public IPs"
  type        = bool
  default     = true
}

variable "public_network_access_enabled" {
  description = "Enable or disable public network access to workspace"
  type        = bool
  default     = false
}

variable "network_security_group_rules_required" {
  description = "NSG rules required for data/control plane communication"
  type        = string
  default     = "NoAzureDatabricksRules"
}

variable "vnet_id" {
  description = "Virtual Network ID for Databricks VNet injection"
  type        = string
}

variable "private_subnet_name" {
  description = "Name of the private subnet for Databricks workspace"
  type        = string
}

variable "public_subnet_name" {
  description = "Name of the public subnet for Databricks workspace"
  type        = string
}

variable "private_nsg_assoc_id" {
  description = "NSG association ID for the private subnet"
  type        = string
}

variable "public_nsg_assoc_id" {
  description = "NSG association ID for the public subnet"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the Databricks workspace"
  type        = map(string)
  default     = {}
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID to send logs & metrics"
  type        = string
}

variable "managed_resource_group_name" {
  description = "Optional: Managed RG name for Databricks (default auto-created)"
  type        = string
  default     = ""
}
