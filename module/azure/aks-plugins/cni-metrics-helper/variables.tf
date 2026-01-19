# CNI Metrics Helper Module Variables

variable "install_cni_metrics_helper" {
  description = "Whether to install CNI Metrics Helper"
  type        = bool
  default     = false
}

variable "cni_metrics_helper_release_name" {
  description = "Name of the CNI Metrics Helper Helm release"
  type        = string
  default     = "cni-metrics-helper"
}

variable "cni_metrics_helper_repository" {
  description = "CNI Metrics Helper Helm repository URL"
  type        = string
  default     = "https://prometheus-community.github.io/helm-charts"
}

variable "cni_metrics_helper_version" {
  description = "CNI Metrics Helper Helm chart version"
  type        = string
  default     = "0.1.0"
}

variable "namespace" {
  description = "Kubernetes namespace for CNI Metrics Helper"
  type        = string
  default     = "kube-system"
}

variable "cni_metrics_helper_values_file" {
  description = "Path to CNI Metrics Helper values file"
  type        = string
  default     = ""
}

variable "wait_for_deployment" {
  description = "Wait for deployment to be ready"
  type        = bool
  default     = false
}

variable "helm_timeout" {
  description = "Helm deployment timeout in seconds"
  type        = number
  default     = 300
}

variable "force_update" {
  description = "Force update the Helm release"
  type        = bool
  default     = true
}

variable "recreate_pods" {
  description = "Recreate pods during update"
  type        = bool
  default     = false
}

variable "aks_cluster_dependency" {
  description = "AKS cluster dependency for module ordering"
  type        = any
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "kubectl_image" {
  description = "Kubectl container image with digest for security and integrity"
  type        = string
  # Pin to a specific digest to ensure image integrity
  # To get the digest: docker pull mcr.microsoft.com/oss/kubernetes/kubectl:v1.28.3 && docker inspect --format='{{index .RepoDigests 0}}' mcr.microsoft.com/oss/kubernetes/kubectl:v1.28.3
  default     = "mcr.microsoft.com/oss/kubernetes/kubectl@sha256:a6c8a678552ae337c8116e517077a3e0c935f9e60c5f354d7f5e7b6e0e6e5cb9"
}