variable "enable_kube_state_metrics" {
  type        = bool
  default     = false
  description = "do you want to install the heml release for kube state metrics"
}

variable "aks_cluster_dependency" {
  description = "Cluster dependency for module ordering"
  type        = any
}

variable "kube_state_metrics_helm_release_name" {
  type        = string
  default     = "kube-state-metrics"
  description = "name of the helm release for kube state metrics"
}

variable "kube_state_metrics_namespace_name" {
  type        = string
  default     = "kube-system"
  description = "namespace name of kube state metrics"
}

variable "kube_state_metrics_chart_version" {
  type        = string
  default     = "5.16.0"
  description = "version of the kube state metrics helm chart"
}
variable "kube_state_metrics_chart_repository" {
  type        = string
  default     = "https://prometheus-community.github.io/helm-charts"
  description = "helm chart repository for kube state metrics"
}

variable "kube_state_metrics_chart_name" {
  type        = string
  default     = "kube-state-metrics"
  description = "chart name of the kube state metrics"
}

