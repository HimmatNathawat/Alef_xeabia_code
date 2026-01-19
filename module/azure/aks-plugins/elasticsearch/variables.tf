variable "aks_cluster_dependency" {
  description = "Cluster dependency for module ordering"
  type        = any
}

variable "elasticsearch_helm_release_name" {
  type        = string
  default     = "elasticsearch"
  description = "Name of the Helm release for Elasticsearch"
}

variable "elasticsearch_namespace" {
  type        = string
  default     = "demo"
  description = "Kubernetes namespace where Elasticsearch will be installed"
}

variable "create_namespace" {
  type        = bool
  default     = true
  description = "Create the namespace if it doesn't exist"
}

variable "elasticsearch_chart_version" {
  type        = string
  default     = "7.17.3"
  description = "Version of the Elasticsearch Helm chart"
}

variable "elasticsearch_helm_values_file" {
  type        = string
  default     = ""
  description = "Path to a YAML values file to pass to the Helm release (optional)"

  validation {
    condition     = var.elasticsearch_helm_values_file == "" || fileexists(var.elasticsearch_helm_values_file)
    error_message = "Values file path must exist if provided."
  }
}

variable "atomic" {
  type        = bool
  default     = true
  description = "If true, installation process purges chart on fail. The 'wait' flag will be set automatically if 'atomic' is true"
}

variable "wait" {
  type        = bool
  default     = true
  description = "Will wait until all resources are in a ready state before marking the release as successful"
}

variable "helm_timeout" {
  type        = number
  default     = 600
  description = "Time in seconds to wait for any individual Kubernetes operation (like Jobs for hooks)"
}

variable "cleanup_on_fail" {
  type        = bool
  default     = true
  description = "Allow deletion of new resources created in this upgrade when upgrade fails"
}

variable "force_update" {
  type        = bool
  default     = false
  description = "Force resource update through delete/recreate if needed"
}

variable "recreate_pods" {
  type        = bool
  default     = false
  description = "Perform pods restart during upgrade/rollback"
}

variable "replace" {
  type        = bool
  default     = false
  description = "Re-use the given name, even if that name is already used. This is unsafe in production"
}

