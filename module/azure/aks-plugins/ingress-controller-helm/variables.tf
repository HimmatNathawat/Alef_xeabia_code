# Helm deployment options (optional)
variable "enable_ingress_controller" {
  description = "If true, install ingress via Helm chart instead of raw manifests"
  type        = bool
  default     = false
}

variable "ingress_helm_release_name" {
  description = "Helm release name for the ingress controller"
  type        = string
  default     = "ingress-nginx"
}

variable "ingress_helm_repository" {
  description = "Helm chart repository URL"
  type        = string
  default     = "https://kubernetes.github.io/ingress-nginx"
}

variable "ingress_helm_chart" {
  description = "Helm chart name"
  type        = string
  default     = "ingress-nginx"
}

variable "ingress_helm_version" {
  description = "Optional Helm chart version"
  type        = string
  default     = ""
}

variable "ingress_helm_values_file" {
  description = "Path to a YAML values file to pass to the Helm release (optional)"
  type        = string
  default     = ""

  validation {
    condition     = var.ingress_helm_values_file == "" || fileexists(var.ingress_helm_values_file)
    error_message = "Values file path must exist if provided."
  }
}

variable "ingress_service_account_name" {
  description = "Service account name used by the ingress controller (for RBAC binding). If empty, the chart default will be used."
  type        = string
  default     = ""
}

variable "ingress_grant_cluster_admin" {
  description = "If true, create a ClusterRoleBinding granting cluster-admin to the ingress service account"
  type        = bool
  default     = false
}

variable "ingress_namespace" {
  description = "Kubernetes namespace to install the ingress controller into"
  type        = string
  default     = "ingress-nginx"
}
variable "aks_cluster_dependency" {
  type    = any
  default = {}
}