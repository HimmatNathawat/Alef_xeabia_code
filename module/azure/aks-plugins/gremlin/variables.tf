variable "install_gremlin" {
  description = "Whether to install the Gremlin agent"
  type        = bool
  default     = false
}

variable "helm_release_name" {
  description = "Helm release name for Gremlin"
  type        = string
  default     = ""
}

variable "namespace" {
  description = "Namespace where Gremlin will be deployed"
  type        = string
  default     = ""
}

variable "create_namespace" {
  description = "Whether to create the namespace"
  type        = bool
  default     = true
}

variable "chart_name" {
  description = "Gremlin chart name"
  type        = string
  default     = ""
}

variable "helm_repository" {
  description = "Repository hosting the Gremlin chart"
  type        = string
  default     = ""
}

variable "chart_version" {
  description = "Gremlin chart version"
  type        = string
  default     = ""
}

variable "gremlin_values_file" {
  description = "Path to the Gremlin Helm values file"
  type        = string
  default     = ""
}

variable "gremlin_team_secret" {
  description = "Gremlin team secret value (from Key Vault or provided directly)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "gremlin_team_secret_key" {
  description = "Helm value key for the Gremlin team secret"
  type        = string
  default     = ""
}

variable "extra_set_sensitive" {
  description = "Additional Helm set_sensitive blocks as a map of name=>value"
  type        = map(string)
  default     = {}
}

variable "aks_cluster_dependency" {
  description = "Optional dependencies ensuring the AKS cluster exists"
  type        = list(any)
  default     = []
}

variable "helm_timeout" {
  description = "Timeout for the Helm release"
  type        = number
  default     = 600
}

variable "helm_wait" {
  description = "Whether to wait for the release to complete"
  type        = bool
  default     = true
}

variable "helm_force_update" {
  description = "Whether to force update the release"
  type        = bool
  default     = true
}

variable "helm_replace" {
  description = "Whether to replace the release if it already exists"
  type        = bool
  default     = false
}

variable "helm_cleanup_on_fail" {
  description = "Whether to clean up resources on failure"
  type        = bool
  default     = true
}

