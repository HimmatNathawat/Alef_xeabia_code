# Skooner Configuration
variable "enable_skooner" {
  description = "Enable Skooner installation"
  type        = bool
  default     = false
}

variable "skooner_release_name" {
  description = "Name of the Skooner Helm release"
  type        = string
  default     = "skooner"
}

variable "skooner_helm_repo_name" {
  description = "Skooner Helm repository name"
  type        = string
  default     = "https://charts.christianhuth.de"
}

variable "skooner_version" {
  description = "Skooner Helm chart version"
  type        = string
  default     = "0.1.0"
}

variable "skooner_values_file" {
  description = "Path to Skooner values file"
  type        = string
  default     = ""
}

variable "namespace" {
  description = "Kubernetes namespace for Skooner"
  type        = string
  default     = "kube-system"
}

# Basic Configuration
variable "replica_count" {
  description = "Number of Skooner replicas"
  type        = number
  default     = 1
}

# Image Configuration
variable "image_repository" {
  description = "Skooner image repository"
  type        = string
  default     = "christianhuth/skooner"
}

variable "image_tag" {
  description = "Skooner image tag"
  type        = string
  default     = "latest"
}

variable "image_pull_policy" {
  description = "Image pull policy"
  type        = string
  default     = "IfNotPresent"
}

variable "image_pull_secrets" {
  description = "Image pull secrets"
  type        = list(string)
  default     = []
}

# Service Configuration
variable "service_type" {
  description = "Service type"
  type        = string
  default     = "ClusterIP"
}

variable "service_port" {
  description = "Service port"
  type        = number
  default     = 80
}

variable "service_target_port" {
  description = "Service target port"
  type        = number
  default     = 8080
}

variable "service_annotations" {
  description = "Service annotations"
  type        = map(string)
  default     = {}
}

# Ingress Configuration
variable "ingress_enabled" {
  description = "Enable ingress"
  type        = bool
  default     = false
}

variable "ingress_class_name" {
  description = "Ingress class name"
  type        = string
  default     = ""
}

variable "ingress_annotations" {
  description = "Ingress annotations"
  type        = map(string)
  default     = {}
}

variable "ingress_host" {
  description = "Ingress host"
  type        = string
  default     = ""
}

variable "ingress_path" {
  description = "Ingress path"
  type        = string
  default     = "/"
}

variable "ingress_path_type" {
  description = "Ingress path type"
  type        = string
  default     = "Prefix"
}

variable "ingress_tls" {
  description = "Ingress TLS configuration"
  type = list(object({
    secretName = string
    hosts      = list(string)
  }))
  default = []
}

# Resource Configuration
variable "resources_limits_cpu" {
  description = "CPU limits"
  type        = string
  default     = "500m"
}

variable "resources_limits_memory" {
  description = "Memory limits"
  type        = string
  default     = "512Mi"
}

variable "resources_requests_cpu" {
  description = "CPU requests"
  type        = string
  default     = "100m"
}

variable "resources_requests_memory" {
  description = "Memory requests"
  type        = string
  default     = "128Mi"
}

# Scheduling Configuration
variable "node_selector" {
  description = "Node selector"
  type        = map(string)
  default     = {}
}

variable "tolerations" {
  description = "Tolerations"
  type = list(object({
    key      = string
    operator = string
    value    = optional(string)
    effect   = optional(string)
  }))
  default = []
}

variable "affinity" {
  description = "Affinity rules"
  type        = map(any)
  default     = {}
}

# Security Context Configuration
variable "security_context_run_as_non_root" {
  description = "Run as non-root user"
  type        = bool
  default     = true
}

variable "security_context_run_as_user" {
  description = "Run as user ID"
  type        = number
  default     = 1000
}

variable "security_context_run_as_group" {
  description = "Run as group ID"
  type        = number
  default     = 1000
}

variable "security_context_fs_group" {
  description = "FS group ID"
  type        = number
  default     = 1000
}

variable "pod_security_context_run_as_non_root" {
  description = "Pod security context run as non-root"
  type        = bool
  default     = true
}

variable "pod_security_context_run_as_user" {
  description = "Pod security context run as user"
  type        = number
  default     = 1000
}

variable "pod_security_context_run_as_group" {
  description = "Pod security context run as group"
  type        = number
  default     = 1000
}

variable "pod_security_context_fs_group" {
  description = "Pod security context FS group"
  type        = number
  default     = 1000
}

# Service Account Configuration
variable "service_account_create" {
  description = "Create service account"
  type        = bool
  default     = true
}

variable "service_account_name" {
  description = "Service account name"
  type        = string
  default     = ""
}

variable "service_account_annotations" {
  description = "Service account annotations"
  type        = map(string)
  default     = {}
}

# RBAC Configuration
variable "rbac_create" {
  description = "Create RBAC resources"
  type        = bool
  default     = true
}

# Pod Disruption Budget Configuration
variable "pod_disruption_budget_enabled" {
  description = "Enable pod disruption budget"
  type        = bool
  default     = false
}

variable "pod_disruption_budget_min_available" {
  description = "Pod disruption budget min available"
  type        = number
  default     = 1
}

variable "pod_disruption_budget_max_unavailable" {
  description = "Pod disruption budget max unavailable"
  type        = number
  default     = 1
}

# Network Policy Configuration
variable "network_policy_enabled" {
  description = "Enable network policy"
  type        = bool
  default     = false
}

variable "network_policy_ingress" {
  description = "Network policy ingress rules"
  type        = list(any)
  default     = []
}

variable "network_policy_egress" {
  description = "Network policy egress rules"
  type        = list(any)
  default     = []
}

# Monitoring Configuration
variable "monitoring_enabled" {
  description = "Enable monitoring"
  type        = bool
  default     = false
}

variable "service_monitor_enabled" {
  description = "Enable service monitor"
  type        = bool
  default     = false
}

variable "service_monitor_namespace" {
  description = "Service monitor namespace"
  type        = string
  default     = ""
}

variable "service_monitor_labels" {
  description = "Service monitor labels"
  type        = map(string)
  default     = {}
}

variable "service_monitor_interval" {
  description = "Service monitor interval"
  type        = string
  default     = "30s"
}

variable "service_monitor_scrape_timeout" {
  description = "Service monitor scrape timeout"
  type        = string
  default     = "10s"
}

# Health Check Configuration
variable "health_check_enabled" {
  description = "Enable health check"
  type        = bool
  default     = true
}

variable "health_check_initial_delay_seconds" {
  description = "Health check initial delay"
  type        = number
  default     = 30
}

variable "health_check_period_seconds" {
  description = "Health check period"
  type        = number
  default     = 10
}

variable "health_check_timeout_seconds" {
  description = "Health check timeout"
  type        = number
  default     = 5
}

variable "health_check_failure_threshold" {
  description = "Health check failure threshold"
  type        = number
  default     = 3
}

variable "health_check_success_threshold" {
  description = "Health check success threshold"
  type        = number
  default     = 1
}

# Liveness Probe Configuration
variable "liveness_probe_enabled" {
  description = "Enable liveness probe"
  type        = bool
  default     = true
}

variable "liveness_probe_initial_delay_seconds" {
  description = "Liveness probe initial delay"
  type        = number
  default     = 30
}

variable "liveness_probe_period_seconds" {
  description = "Liveness probe period"
  type        = number
  default     = 10
}

variable "liveness_probe_timeout_seconds" {
  description = "Liveness probe timeout"
  type        = number
  default     = 5
}

variable "liveness_probe_failure_threshold" {
  description = "Liveness probe failure threshold"
  type        = number
  default     = 3
}

variable "liveness_probe_success_threshold" {
  description = "Liveness probe success threshold"
  type        = number
  default     = 1
}

# Readiness Probe Configuration
variable "readiness_probe_enabled" {
  description = "Enable readiness probe"
  type        = bool
  default     = true
}

variable "readiness_probe_initial_delay_seconds" {
  description = "Readiness probe initial delay"
  type        = number
  default     = 5
}

variable "readiness_probe_period_seconds" {
  description = "Readiness probe period"
  type        = number
  default     = 10
}

variable "readiness_probe_timeout_seconds" {
  description = "Readiness probe timeout"
  type        = number
  default     = 5
}

variable "readiness_probe_failure_threshold" {
  description = "Readiness probe failure threshold"
  type        = number
  default     = 3
}

variable "readiness_probe_success_threshold" {
  description = "Readiness probe success threshold"
  type        = number
  default     = 1
}

# Pod Configuration
variable "pod_annotations" {
  description = "Pod annotations"
  type        = map(string)
  default     = {}
}

variable "pod_labels" {
  description = "Pod labels"
  type        = map(string)
  default     = {}
}

# Deployment Configuration
variable "deployment_strategy" {
  description = "Deployment strategy"
  type        = string
  default     = "RollingUpdate"
}

variable "deployment_revision_history_limit" {
  description = "Deployment revision history limit"
  type        = number
  default     = 10
}

variable "deployment_progress_deadline_seconds" {
  description = "Deployment progress deadline"
  type        = number
  default     = 600
}

# Environment Configuration
variable "node_env" {
  description = "Node environment"
  type        = string
  default     = "production"
}

variable "log_level" {
  description = "Log level"
  type        = string
  default     = "info"
}

variable "debug_enabled" {
  description = "Enable debug mode"
  type        = bool
  default     = false
}

variable "extra_env" {
  description = "Extra environment variables"
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "extra_volumes" {
  description = "Extra volumes"
  type        = list(any)
  default     = []
}

variable "extra_volume_mounts" {
  description = "Extra volume mounts"
  type        = list(any)
  default     = []
}

variable "extra_args" {
  description = "Extra arguments"
  type        = list(string)
  default     = []
}

# ConfigMap and Secret Configuration
variable "configmap_enabled" {
  description = "Enable ConfigMap"
  type        = bool
  default     = false
}

variable "configmap_data" {
  description = "ConfigMap data"
  type        = map(string)
  default     = {}
}

variable "secret_enabled" {
  description = "Enable Secret"
  type        = bool
  default     = false
}

variable "secret_data" {
  description = "Secret data"
  type        = map(string)
  default     = {}
}

# Persistent Volume Configuration
variable "persistence_enabled" {
  description = "Enable persistence"
  type        = bool
  default     = false
}

variable "persistence_storage_class" {
  description = "Persistence storage class"
  type        = string
  default     = ""
}

variable "persistence_access_mode" {
  description = "Persistence access mode"
  type        = string
  default     = "ReadWriteOnce"
}

variable "persistence_size" {
  description = "Persistence size"
  type        = string
  default     = "1Gi"
}

variable "persistence_annotations" {
  description = "Persistence annotations"
  type        = map(string)
  default     = {}
}

# Helm Configuration
variable "helm_timeout" {
  description = "Helm timeout"
  type        = number
  default     = 300
}

variable "helm_wait" {
  description = "Helm wait"
  type        = bool
  default     = true
}

variable "helm_force_update" {
  description = "Helm force update"
  type        = bool
  default     = true
}

variable "helm_replace" {
  description = "Helm replace"
  type        = bool
  default     = true
}

# Namespace Configuration
variable "namespace_create" {
  description = "Create namespace"
  type        = bool
  default     = false
}

variable "namespace_labels" {
  description = "Namespace labels"
  type        = map(string)
  default     = {}
}

variable "namespace_annotations" {
  description = "Namespace annotations"
  type        = map(string)
  default     = {}
}

# Azure Configuration
variable "azure_enabled" {
  description = "Enable Azure integration"
  type        = bool
  default     = false
}

variable "azure_subscription_id" {
  description = "Azure subscription ID"
  type        = string
  default     = ""
}

variable "azure_tenant_id" {
  description = "Azure tenant ID"
  type        = string
  default     = ""
}

variable "azure_resource_group" {
  description = "Azure resource group"
  type        = string
  default     = ""
}

variable "azure_cluster_name" {
  description = "Azure cluster name"
  type        = string
  default     = ""
}

variable "azure_location" {
  description = "Azure location"
  type        = string
  default     = ""
}

# AKS Configuration
variable "aks_enabled" {
  description = "Enable AKS integration"
  type        = bool
  default     = false
}

variable "aks_cluster_name" {
  description = "AKS cluster name"
  type        = string
  default     = ""
}

variable "aks_resource_group" {
  description = "AKS resource group"
  type        = string
  default     = ""
}

variable "aks_location" {
  description = "AKS location"
  type        = string
  default     = ""
}

variable "aks_node_resource_group" {
  description = "AKS node resource group"
  type        = string
  default     = ""
}

# Skooner Specific Configuration
variable "skooner_ui_enabled" {
  description = "Enable Skooner UI"
  type        = bool
  default     = true
}

variable "skooner_ui_port" {
  description = "Skooner UI port"
  type        = number
  default     = 8080
}

variable "skooner_ui_path" {
  description = "Skooner UI path"
  type        = string
  default     = "/"
}

variable "skooner_api_enabled" {
  description = "Enable Skooner API"
  type        = bool
  default     = true
}

variable "skooner_api_port" {
  description = "Skooner API port"
  type        = number
  default     = 8081
}

variable "skooner_api_path" {
  description = "Skooner API path"
  type        = string
  default     = "/api"
}

variable "skooner_auth_enabled" {
  description = "Enable Skooner authentication"
  type        = bool
  default     = false
}

variable "skooner_auth_type" {
  description = "Skooner authentication type"
  type        = string
  default     = "none"
}

variable "skooner_auth_oidc_enabled" {
  description = "Enable OIDC authentication"
  type        = bool
  default     = false
}

variable "skooner_auth_oidc_issuer" {
  description = "OIDC issuer"
  type        = string
  default     = ""
}

variable "skooner_auth_oidc_client_id" {
  description = "OIDC client ID"
  type        = string
  default     = ""
}

variable "skooner_auth_oidc_client_secret" {
  description = "OIDC client secret"
  type        = string
  default     = ""
}

variable "skooner_auth_oidc_scopes" {
  description = "OIDC scopes"
  type        = list(string)
  default     = ["openid", "profile", "email"]
}

variable "skooner_rbac_enabled" {
  description = "Enable Skooner RBAC"
  type        = bool
  default     = true
}

variable "skooner_rbac_cluster_role" {
  description = "Skooner cluster role"
  type        = string
  default     = "skooner"
}

variable "skooner_rbac_role" {
  description = "Skooner role"
  type        = string
  default     = "skooner"
}

variable "skooner_metrics_enabled" {
  description = "Enable Skooner metrics"
  type        = bool
  default     = false
}

variable "skooner_metrics_port" {
  description = "Skooner metrics port"
  type        = number
  default     = 9090
}

variable "skooner_metrics_path" {
  description = "Skooner metrics path"
  type        = string
  default     = "/metrics"
}

variable "skooner_logging_enabled" {
  description = "Enable Skooner logging"
  type        = bool
  default     = true
}

variable "skooner_logging_level" {
  description = "Skooner logging level"
  type        = string
  default     = "info"
}

variable "skooner_logging_format" {
  description = "Skooner logging format"
  type        = string
  default     = "json"
}

variable "skooner_cache_enabled" {
  description = "Enable Skooner cache"
  type        = bool
  default     = true
}

variable "skooner_cache_ttl" {
  description = "Skooner cache TTL"
  type        = number
  default     = 300
}

variable "skooner_cache_max_size" {
  description = "Skooner cache max size"
  type        = number
  default     = 1000
}

variable "skooner_security_enabled" {
  description = "Enable Skooner security"
  type        = bool
  default     = true
}

variable "skooner_security_cors_enabled" {
  description = "Enable CORS"
  type        = bool
  default     = true
}

variable "skooner_security_cors_origins" {
  description = "CORS origins"
  type        = list(string)
  default     = ["*"]
}

variable "skooner_security_cors_methods" {
  description = "CORS methods"
  type        = list(string)
  default     = ["GET", "POST", "PUT", "DELETE", "OPTIONS"]
}

variable "skooner_security_cors_headers" {
  description = "CORS headers"
  type        = list(string)
  default     = ["Content-Type", "Authorization"]
}

variable "skooner_security_csrf_enabled" {
  description = "Enable CSRF protection"
  type        = bool
  default     = true
}

variable "skooner_security_csrf_secret" {
  description = "CSRF secret"
  type        = string
  default     = ""
}

variable "skooner_performance_enabled" {
  description = "Enable Skooner performance optimizations"
  type        = bool
  default     = true
}

variable "skooner_performance_workers" {
  description = "Skooner performance workers"
  type        = number
  default     = 2
}

variable "skooner_performance_max_connections" {
  description = "Skooner max connections"
  type        = number
  default     = 1000
}

variable "skooner_performance_timeout" {
  description = "Skooner performance timeout"
  type        = number
  default     = 30
}

# Helm Deployment Configuration
variable "create_namespace" {
  description = "Create namespace if it doesn't exist"
  type        = bool
  default     = false
}

variable "wait" {
  description = "Wait for deployment to complete"
  type        = bool
  default     = true
}

variable "timeout" {
  description = "Helm timeout in seconds"
  type        = number
  default     = 300
}

variable "replace" {
  description = "Replace existing release"
  type        = bool
  default     = true
}

variable "force_update" {
  description = "Force update even if no changes"
  type        = bool
  default     = true
}

# Tags
variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "aks_cluster_dependency" {
  type = any
}
