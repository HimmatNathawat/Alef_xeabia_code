variable "install_linkerd" {
  description = "Whether to install the Linkerd control plane"
  type        = bool
  default     = false
}

variable "aks_cluster_dependency" {
  description = "Resource to depend on to ensure the AKS cluster exists before deploying Linkerd"
  type        = any
  default     = null
}

variable "namespace" {
  description = "Namespace where Linkerd control plane will be installed"
  type        = string
  default     = "linkerd"
}

variable "additional_namespace_labels" {
  description = "Additional labels to apply to the Linkerd namespace"
  type        = map(string)
  default     = {}
}

variable "linkerd_helm_repository" {
  description = "Helm repository for Linkerd charts"
  type        = string
  default     = "https://helm.linkerd.io/stable"
}

variable "linkerd_crd_chart" {
  description = "Linkerd CRD chart name"
  type        = string
  default     = "linkerd-crds"
}

variable "linkerd_control_plane_chart" {
  description = "Linkerd control plane chart name"
  type        = string
  default     = "linkerd-control-plane"
}

variable "linkerd_crd_release_name" {
  description = "Helm release name for Linkerd CRDs"
  type        = string
  default     = "linkerd-crds"
}

variable "linkerd_control_plane_release_name" {
  description = "Helm release name for Linkerd control plane"
  type        = string
  default     = "linkerd-control-plane"
}

variable "linkerd_crd_helm_version" {
  description = "Helm chart version for Linkerd CRDs"
  type        = string
}

variable "linkerd_control_plane_helm_version" {
  description = "Helm chart version for Linkerd control plane"
  type        = string
}

variable "linkerd_values_file" {
  description = "Optional values file to customise Linkerd installation"
  type        = string
  default     = ""
}

variable "trust_anchor_common_name" {
  description = "Common name for the Linkerd trust anchor certificate"
  type        = string
  default     = "identity.linkerd.cluster.local"
}

variable "trust_anchor_validity_hours" {
  description = "Validity period (in hours) for the trust anchor certificate"
  type        = number
  default     = 8760
}

variable "issuer_validity_hours" {
  description = "Validity period (in hours) for the issuer certificate"
  type        = number
  default     = 8760
}

variable "atomic" {
  type        = bool
  default     = true
  description = "If true, installation process purges chart on fail. The 'wait' flag will be set automatically if 'atomic' is true"
}

variable "wait" {
  type        = bool
  default     = false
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
