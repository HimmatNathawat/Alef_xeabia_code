# AKS Karpenter Module Variables

variable "enable_karpenter" {
  description = "Enable or disable Karpenter deployment"
  type        = bool
  default     = false
}

variable "cluster_name" {
  description = "The name of the AKS cluster"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the AKS cluster is located"
  type        = string
}

variable "location" {
  description = "The Azure region where the AKS cluster is located"
  type        = string
}

variable "aks_cluster_id" {
  description = "The ID of the AKS cluster"
  type        = string
}

variable "aks_cluster_identity_principal_id" {
  description = "The principal ID of the AKS cluster's Kubelet identity"
  type        = string
}

variable "aks_cluster_kube_config_raw" {
  description = "The raw kubeconfig of the AKS cluster"
  type        = string
  sensitive   = true
}

variable "aks_cluster_endpoint" {
  description = "The endpoint of the AKS cluster"
  type        = string
}

variable "vnet_id" {
  description = "The ID of the Virtual Network where AKS is deployed"
  type        = string
}

variable "aks_subnet_id" {
  description = "The ID of the subnet where AKS nodes are deployed"
  type        = string
}

variable "vnet_subnet_id" {
  description = "The ID of the subnet for Karpenter (same as aks_subnet_id)"
  type        = string
}

variable "aks_node_resource_group_name" {
  description = "The name of the AKS node resource group (MC_* resource group)"
  type        = string
}

variable "karpenter_identity_name" {
  description = "The name for the user-assigned managed identity for Karpenter"
  type        = string
  default     = "karpenter-identity"
}

variable "karpenter_version" {
  description = "The version of Karpenter to install (e.g., '1.0.0'). If not set, auto-upgrade may happen"
  type        = string
  default     = "1.0.0"
}

variable "karpenter_values" {
  description = "Path to a YAML file containing Karpenter Helm chart values"
  type        = string
  default     = ""
}

# karpenter_release_train removed - not needed for Helm releases

variable "karpenter_namespace" {
  description = "The namespace where Karpenter will be installed"
  type        = string
  default     = "karpenter"
}

# karpenter_provisioner_name removed - not used in Helm configuration

variable "vm_size_family" {
  description = "The VM size family for Karpenter to provision (e.g., Standard_D, Standard_E)"
  type        = string
  default     = "Standard_D"
}

variable "min_cpu" {
  description = "Minimum CPU requested for nodes provisioned by Karpenter"
  type        = string
  default     = "1"
}

variable "min_memory" {
  description = "Minimum memory requested for nodes provisioned by Karpenter"
  type        = string
  default     = "2Gi"
}

variable "max_pods" {
  description = "Maximum pods per node for nodes provisioned by Karpenter"
  type        = string
  default     = "110"
}

variable "max_nodes" {
  description = "Maximum number of nodes Karpenter can provision"
  type        = string
  default     = "10"
}

variable "priority_class" {
  description = "The Kubernetes PriorityClass to apply to Karpenter-provisioned nodes"
  type        = string
  default     = "system-node-critical"
}

variable "taints" {
  description = "Taints to apply to Karpenter-provisioned nodes"
  type        = map(string)
  default     = {}
}

variable "labels" {
  description = "Labels to apply to Karpenter-provisioned nodes"
  type        = map(string)
  default     = {}
}

variable "annotations" {
  description = "Annotations to apply to Karpenter-provisioned nodes"
  type        = map(string)
  default     = {}
}

variable "managed_identity_name" {
  description = "Name of the managed identity for Karpenter"
  type        = string
  default     = "karpentermsi"
}

variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}

variable "karpenter_bootstrap_token" {
  description = "32 char token"
  type        = string
  default     = "bootstrap-token-tzxe45"
}

variable "kubelet_identity_client_id" {
  description = "Client ID of the Kubelet identity"
  type        = string
  default     = "45a02061-91ed-4713-97d8-7921861c74c7"
}

# NodePool Configuration
variable "nodepool_configs" {
  description = "Map of NodePool configurations"
  type = map(object({
    name          = string
    description   = string
    cpu_limit     = string
    memory_limit  = string
    capacity_type = string
    sku_cpu       = list(string)
    sku_family    = list(string)
    labels        = map(string)
  }))
  default = {}
}

variable "nodeclass_file" {
  description = "Path to AKSNodeClass YAML file"
  type        = string
  default     = ""
}

variable "create_nodeclass" {
  description = "Whether to create AKSNodeClass"
  type        = bool
  default     = false
}

# AKSNodeClass Configuration
variable "nodeclass_name" {
  description = "Name of the AKSNodeClass"
  type        = string
  default     = "default"
}

variable "image_family" {
  description = "Image family for the AKSNodeClass (Ubuntu2204, Ubuntu2004, etc.)"
  type        = string
  default     = "Ubuntu2204"
}

variable "os_disk_size_gb" {
  description = "OS disk size in GB for the AKSNodeClass"
  type        = number
  default     = 128
}

# Tag Configuration
variable "environment" {
  description = "Environment tag for the AKSNodeClass"
  type        = string
  default     = "non-prod"
}

variable "project" {
  description = "Project tag for the AKSNodeClass"
  type        = string
  default     = "AlefEducation"
}

variable "managed_by" {
  description = "Managed by tag for the AKSNodeClass"
  type        = string
  default     = "terraform"
}

variable "created_by" {
  description = "Created by tag for the AKSNodeClass"
  type        = string
  default     = "aks-module"
}

variable "purpose" {
  description = "Purpose tag for the AKSNodeClass"
  type        = string
  default     = "karpenter-node-provisioning"
}

variable "component" {
  description = "Component tag for the AKSNodeClass"
  type        = string
  default     = "karpenter"
}

variable "owner" {
  description = "Owner tag for the AKSNodeClass"
  type        = string
  default     = "devops-team"
}

variable "build" {
  description = "Build tag for the AKSNodeClass"
  type        = string
  default     = "IAC"
}
variable "modified_by" {
  description = "Modified By tag for the AKSNodeClass"
  type        = string
  default     = "Terraform"
}
variable "crown_jewel" {
  description = "CrownJewel tag for the AKSNodeClass"
  type        = string
  default     = "Yes"
}


variable "bia" {
  description = "BIA tag for the AKSNodeClass"
  type        = string
  default     = "Medium"
}

variable "data_tag" {
  description = "Data tag for the AKSNodeClass"
  type        = string
  default     = "Non-PII"
}

# Kubelet Configuration
variable "cpu_manager_policy" {
  description = "CPU manager policy for kubelet"
  type        = string
  default     = "static"
}

variable "cpu_cfs_quota" {
  description = "Enable CPU CFS quota for kubelet"
  type        = bool
  default     = true
}

variable "cpu_cfs_quota_period" {
  description = "CPU CFS quota period for kubelet"
  type        = string
  default     = "100ms"
}

variable "image_gc_high_threshold_percent" {
  description = "Image garbage collection high threshold percent"
  type        = number
  default     = 85
}

variable "image_gc_low_threshold_percent" {
  description = "Image garbage collection low threshold percent"
  type        = number
  default     = 80
}

variable "topology_manager_policy" {
  description = "Topology manager policy for kubelet"
  type        = string
  default     = "best-effort"
}

variable "container_log_max_size" {
  description = "Maximum size of container log files"
  type        = string
  default     = "50Mi"
}

variable "container_log_max_files" {
  description = "Maximum number of container log files"
  type        = number
  default     = 5
}

variable "pod_pids_limit" {
  description = "Pod process ID limit"
  type        = number
  default     = 4096
}

variable "allowed_unsafe_sysctls" {
  description = "Allowed unsafe sysctls for kubelet"
  type        = list(string)
  default = [
    "kernel.msg*",
    "net.ipv4.route.min_pmtu",
    "net.core.somaxconn"
  ]
}

variable "aks_cluster_dependency" {
  description = "AKS cluster dependency for kubectl_manifest"
  type        = any
}