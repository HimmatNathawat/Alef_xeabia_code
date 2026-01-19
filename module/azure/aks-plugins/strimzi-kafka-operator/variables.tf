variable "aks_cluster_dependency" {
  description = "Cluster dependency for module ordering"
  type        = any
}

variable "strimzi_helm_release_name" {
  type        = string
  default     = "strimzi-kafka-operator"
  description = "Name of the Helm release for Strimzi Kafka operator"
}

variable "strimzi_namespace" {
  type        = string
  default     = "strimzi-operator"
  description = "Kubernetes namespace where Strimzi operator will be installed"
}

variable "create_namespace" {
  type        = bool
  default     = true
  description = "Create the namespace if it doesn't exist"
}

variable "strimzi_chart_version" {
  type        = string
  default     = "0.49.1"
  description = "Version of the Strimzi Kafka operator Helm chart"
}

variable "strimzi_chart_repository" {
  type        = string
  default     = "https://strimzi.io/charts/"
  description = "Helm chart repository URL for Strimzi Kafka operator"
}

variable "strimzi_chart_name" {
  type        = string
  default     = "strimzi-kafka-operator"
  description = "Chart name of the Strimzi Kafka operator"
}

variable "strimzi_helm_values_file" {
  type        = string
  default     = ""
  description = "Path to a YAML values file to pass to the Helm release (optional)"

  validation {
    condition     = var.strimzi_helm_values_file == "" || fileexists(var.strimzi_helm_values_file)
    error_message = "Values file path must exist if provided."
  }
}

variable "watch_namespaces" {
  type        = list(string)
  default     = null
  description = "List of namespaces for the operator to watch. If null or empty, watches all namespaces"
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

