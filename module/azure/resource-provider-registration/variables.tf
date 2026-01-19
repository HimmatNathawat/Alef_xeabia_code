variable "resource_providers" {
  description = "List of Azure resource provider names to register (e.g., ['Microsoft.Compute', 'Microsoft.Storage'])"
  type        = list(string)
}

