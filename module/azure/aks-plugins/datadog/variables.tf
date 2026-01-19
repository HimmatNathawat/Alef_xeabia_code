variable "install_datadog" {
  description = "Whether to install the Datadog agent"
  type        = bool
  default     = false
}

variable "namespace" {
  description = "Namespace where Datadog will be installed"
  type        = string
  default     = "datadog"
}

variable "create_namespace" {
  description = "Whether to create the namespace for Datadog"
  type        = bool
  default     = true
}

variable "namespace_annotations" {
  description = "Annotations applied to the Datadog namespace when created"
  type        = map(string)
  default     = {}
}

variable "namespace_labels" {
  description = "Labels applied to the Datadog namespace when created"
  type        = map(string)
  default     = {}
}

variable "release_name" {
  description = "Helm release name"
  type        = string
  default     = "datadog"
}

variable "helm_repository" {
  description = "Helm repository for the Datadog chart"
  type        = string
  default     = "https://helm.datadoghq.com"
}

variable "chart_name" {
  description = "Datadog Helm chart name"
  type        = string
  default     = "datadog"
}

variable "chart_version" {
  description = "Version of the Datadog Helm chart"
  type        = string
}

variable "datadog_values_file" {
  description = "Optional path to a Datadog Helm values file"
  type        = string
  default     = ""
}

variable "datadog_api_key" {
  description = "Datadog API key"
  type        = string
  sensitive   = true
}

variable "datadog_app_key" {
  description = "Optional Datadog APP key (required for Datadog APM or cluster agent features)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "datadog_site" {
  description = "Datadog site to send data to"
  type        = string
  default     = "datadoghq.com"
}

variable "logs_enabled" {
  description = "Enable Datadog logs agent"
  type        = bool
  default     = true
}

variable "apm_enabled" {
  description = "Enable Datadog APM"
  type        = bool
  default     = true
}

variable "process_agent_enabled" {
  description = "Enable Datadog process agent"
  type        = bool
  default     = false
}

variable "helm_timeout" {
  description = "Timeout for the Helm release (in seconds)"
  type        = number
  default     = 600
}

variable "helm_wait" {
  description = "Whether to wait for the Helm release to complete"
  type        = bool
  default     = true
}

variable "aks_cluster_dependency" {
  description = "Optional dependencies to ensure the AKS cluster exists before deploying Datadog"
  type        = any
  default     = null
}

