# ----------------------------------------------------------------------
# Deployment Metadata
# ----------------------------------------------------------------------

variable "workspace_name" {
  type        = string
  description = "Display name for the Fabric workspace"
}

variable "capacity_display_name" {
  type        = string
  description = "Display name of the Fabric capacity"
}

variable "description" {
  type        = string
  default     = "Fabric workspace"
}