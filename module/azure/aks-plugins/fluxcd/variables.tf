# FluxCD Module Variables

# AKS Configuration
variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group where AKS cluster is located"
  type        = string
}

variable "aks_cluster_dependency" {
  description = "The AKS cluster module output to ensure dependency"
  type        = any
}

# FluxCD Installation Configuration
variable "install_fluxcd" {
  description = "Enable FluxCD installation"
  type        = bool
  default     = false
}

variable "fluxcd_version" {
  description = "FluxCD version to install"
  type        = string
  default     = "2.0.0"
}

variable "fluxcd_sync_version" {
  description = "FluxCD sync version"
  type        = string
  default     = "2.0.0"
}

variable "fluxcd_namespace" {
  description = "Namespace for FluxCD installation"
  type        = string
  default     = "flux-system"
}

# GitHub Configuration
variable "github_organization" {
  description = "GitHub organization name"
  type        = string
}

variable "github_known_host" {
  description = "GitHub known hosts for SSH authentication"
  type        = string
  default     = ""
}

variable "github_token" {
  description = "GitHub token for authentication (alternative to SSH)"
  type        = string
  default     = ""
  sensitive   = true
}

# Authentication Method
variable "use_ssh_auth" {
  description = "Use SSH key authentication instead of GitHub token"
  type        = bool
  default     = true
}

variable "namespaces" {
  description = "Namespaces to ensure exist in the cluster"
  type        = set(string)
  default     = []
}


# Repository Configuration
variable "repositories" {
  description = "Map of repositories with path management configuration"
  type = map(object({
    gitrepo  = string
    branch   = string
    path     = string
    interval = optional(string, "1m")
    include  = optional(list(object({
      fromPath        = string
      repository_name = string
      toPath          = string
    })), [])
    exclude  = optional(string, "")
  }))
  default = {}
}

variable "flux_sync_base_gitrepo" {
  description = "Base Git repositories for FluxCD"
  type = list(object({
    name     = string
    gitrepo  = string
    branch   = string
    url      = string
    interval = string
  }))
  default = []
}

# Namespace Mapping
variable "namespace_repo_mapping" {
  description = "Map team namespaces to their repositories"
  type        = map(string)
  default     = {}
}

# Team Namespaces from AKS Module
variable "team_namespaces" {
  description = "Team namespaces created by AKS module"
  type        = map(any)
  default     = {}
}

# FluxCD Configuration
variable "fluxcd_config" {
  description = "Additional FluxCD configuration"
  type = object({
    log_level     = string
    log_encoding  = string
    watch_all     = bool
    cluster_domain = string
  })
  default = {
    log_level     = "info"
    log_encoding  = "json"
    watch_all     = true
    cluster_domain = "cluster.local"
  }
}

# Git Repository Configuration
variable "git_repo_config" {
  description = "Git repository configuration"
  type = object({
    timeout = string
    recurse_submodules = bool
    verify_gpg = bool
  })
  default = {
    timeout = "20s"
    recurse_submodules = false
    verify_gpg = false
  }
}

# Kustomization Configuration
variable "kustomization_config" {
  description = "Kustomization configuration"
  type = object({
    timeout = string
    retry_interval = string
    prune = bool
    wait = bool
    force = bool
  })
  default = {
    timeout = "5m"
    retry_interval = "30s"
    prune = true
    wait = true
    force = false
  }
}

# Health Check Configuration
variable "health_check" {
  description = "Health check configuration for FluxCD"
  type = object({
    enabled = bool
    interval = string
    timeout = string
  })
  default = {
    enabled = true
    interval = "30s"
    timeout = "10s"
  }
}

# Monitoring Configuration
variable "monitoring" {
  description = "Monitoring configuration for FluxCD"
  type = object({
    enabled = bool
    service_monitor = bool
    prometheus_rule = bool
  })
  default = {
    enabled = true
    service_monitor = true
    prometheus_rule = true
  }
}

# Security Configuration
variable "security" {
  description = "Security configuration for FluxCD"
  type = object({
    network_policy = bool
    pod_security_standards = bool
    rbac = bool
  })
  default = {
    network_policy = true
    pod_security_standards = true
    rbac = true
  }
}

# Resource Limits
variable "resource_limits" {
  description = "Resource limits for FluxCD components"
  type = object({
    cpu_limit = string
    memory_limit = string
    cpu_request = string
    memory_request = string
  })
  default = {
    cpu_limit = "1000m"
    memory_limit = "1Gi"
    cpu_request = "100m"
    memory_request = "128Mi"
  }
}

# Node Selection
variable "node_selector" {
  description = "Node selector for FluxCD pods"
  type        = map(string)
  default     = {}
}

# Tolerations
variable "tolerations" {
  description = "Tolerations for FluxCD pods"
  type = list(object({
    key      = string
    operator = string
    value    = string
    effect   = string
  }))
  default = []
}

# Affinity - Simplified (Optional, like AWS EKS approach)
variable "affinity" {
  description = "Affinity rules for FluxCD pods (optional - let Kubernetes scheduler handle placement)"
  type        = any
  default     = null
}

# Tags
variable "tags" {
  description = "Tags to apply to FluxCD resources"
  type        = map(string)
  default     = {}
}