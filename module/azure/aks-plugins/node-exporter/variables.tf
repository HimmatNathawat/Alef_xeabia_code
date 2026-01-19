# AKS Node Exporter Variables

# Installation Control
variable "install_node_exporter" {
  description = "Whether to install Node Exporter"
  type        = bool
  default     = true
}

# AKS Configuration
variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "aks_cluster_dependency" {
  description = "AKS cluster dependency for proper ordering"
  type        = any
}

# Helm Configuration
variable "helm_release_name" {
  description = "Name of the Helm release"
  type        = string
  default     = "node-exporter"
}

variable "node_exporter_version" {
  description = "Version of the Node Exporter Helm chart"
  type        = string
  default     = "4.44.0"
}

variable "namespace" {
  description = "Kubernetes namespace for Node Exporter"
  type        = string
  default     = "monitoring"
}

variable "create_namespace" {
  description = "Whether to create the namespace"
  type        = bool
  default     = true
}

# ServiceMonitor Configuration (handled by Helm chart values)
variable "enable_service_monitor" {
  description = "Whether to create ServiceMonitor for Prometheus Operator"
  type        = bool
  default     = false
}

variable "service_monitor_namespace" {
  description = "Namespace for ServiceMonitor"
  type        = string
  default     = "monitoring"
}

variable "service_monitor_interval" {
  description = "Scrape interval for ServiceMonitor"
  type        = string
  default     = "15s"
}

# Node Exporter Configuration
variable "enable_prometheus_annotations" {
  description = "Whether to enable Prometheus annotations"
  type        = bool
  default     = true
}

variable "host_network" {
  description = "Whether to use host network"
  type        = bool
  default     = true
}

variable "host_pid" {
  description = "Whether to use host PID"
  type        = bool
  default     = true
}

variable "host_root_fs_mount" {
  description = "Whether to mount host root filesystem"
  type        = bool
  default     = true
}

# Scheduling Configuration
variable "tolerations" {
  description = "Tolerations for Node Exporter pods"
  type = list(object({
    key      = optional(string)
    operator = string
    value    = optional(string)
    effect   = optional(string)
  }))
  default = [
    {
      key      = "CriticalAddonsOnly"
      operator = "Exists"
    },
    {
      operator = "Exists"
    }
  ]
}

variable "node_selector" {
  description = "Node selector for Node Exporter pods"
  type        = map(string)
  default = {
    "kubernetes.io/os" = "linux"
  }
}

# Resource Configuration
variable "resources" {
  description = "Resource limits and requests for Node Exporter"
  type = object({
    limits = object({
      cpu    = string
      memory = string
    })
    requests = object({
      cpu    = string
      memory = string
    })
  })
  default = {
    limits = {
      cpu    = "350m"
      memory = "180Mi"
    }
    requests = {
      cpu    = "302m"
      memory = "180Mi"
    }
  }
}

# Security Configuration
variable "security_context" {
  description = "Security context for Node Exporter"
  type = object({
    fs_group     = number
    run_as_group = number
    run_as_user  = number
    run_as_non_root = bool
  })
  default = {
    fs_group     = 65534
    run_as_group = 65534
    run_as_user  = 65534
    run_as_non_root = true
  }
}

variable "rbac_enabled" {
  description = "Whether to enable RBAC"
  type        = bool
  default     = true
}

variable "service_account_create" {
  description = "Whether to create service account"
  type        = bool
  default     = true
}

# Update Strategy
variable "update_strategy" {
  description = "Update strategy for Node Exporter"
  type = object({
    type = string
    rolling_update = object({
      max_unavailable = number
    })
  })
  default = {
    type = "RollingUpdate"
    rolling_update = {
      max_unavailable = 1
    }
  }
}

# Extra Arguments
variable "extra_args" {
  description = "Extra arguments for Node Exporter"
  type        = list(string)
  default = [
    "--collector.filesystem.ignored-mount-points=^/(sys|dev|proc|sys|var/lib/docker/.+|var/lib/containerd/.+|var/lib/kubelet/.+|run/containerd/.+)($$|/)",
    "--collector.filesystem.ignored-fs-types=^(autofs|binfmt_misc|cgroup2fs|cgroup|configfs|debugfs|devpts|devtmpfs|fusectl|hugetlbfs|mqueue|overlay|proc|procfs|pstore|rpc_pipefs|securityfs|squashfs|sysfs|tracefs)$",
    "--web.listen-address=:9100",
    "--path.rootfs=/host/root"
  ]
}

# Health Checks
variable "liveness_probe" {
  description = "Liveness probe configuration"
  type = object({
    failure_threshold    = number
    initial_delay_seconds = number
    period_seconds       = number
    success_threshold    = number
    timeout_seconds      = number
  })
  default = {
    failure_threshold    = 3
    initial_delay_seconds = 0
    period_seconds       = 10
    success_threshold    = 1
    timeout_seconds      = 1
  }
}

variable "readiness_probe" {
  description = "Readiness probe configuration"
  type = object({
    failure_threshold    = number
    initial_delay_seconds = number
    period_seconds       = number
    success_threshold    = number
    timeout_seconds      = number
  })
  default = {
    failure_threshold    = 3
    initial_delay_seconds = 0
    period_seconds       = 10
    success_threshold    = 1
    timeout_seconds      = 1
  }
}

# Custom Values File
variable "custom_values_file" {
  description = "Path to custom values file (overrides default values)"
  type        = string
  default     = ""
}

# Tags
variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
