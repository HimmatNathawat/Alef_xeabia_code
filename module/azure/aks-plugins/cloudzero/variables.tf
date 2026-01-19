# CloudZero Agent Module Variables

variable "install_cloudzero_agent" {
  description = "Install CloudZero agent"
  type        = bool
  default     = false
}

variable "aks_cluster_dependency" {
  description = "AKS cluster dependency to ensure proper ordering"
  type        = any
  default     = null
}

# CloudZero Configuration
variable "cloudzero_release_name" {
  description = "Name of the CloudZero Helm release"
  type        = string
  default     = "cloudzero-agent"
}

variable "cloudzero_repository" {
  description = "CloudZero Helm repository URL"
  type        = string
  default     = "https://cloudzero.github.io/cloudzero-charts"
}

variable "cloudzero_chart_version" {
  description = "CloudZero Helm chart version"
  type        = string
  default     = ""
}

variable "cloudzero_namespace" {
  description = "Namespace for CloudZero agent"
  type        = string
  default     = "cloudzero"
}

variable "create_namespace" {
  description = "Create namespace if it doesn't exist"
  type        = bool
  default     = true
}

# CloudZero API Configuration
variable "cloudzero_api_key" {
  description = "CloudZero API key"
  type        = string
  sensitive   = true
  default     = ""
}

# Azure Configuration
variable "cluster_name" {
  description = "AKS cluster name"
  type        = string
  default     = ""
}

variable "azure_subscription_id" {
  description = "Azure subscription ID (used as cloudAccountId)"
  type        = string
  default     = ""
}

variable "azure_region" {
  description = "Azure region"
  type        = string
  default     = ""
}

# Docker Registry Secret Configuration
variable "create_docker_registry_secret" {
  description = "Create Docker registry pull secret"
  type        = bool
  default     = false
}

variable "docker_registry_secret_name" {
  description = "Name of the Docker registry pull secret"
  type        = string
  default     = "dockerregistrypullsecret"
}

variable "docker_registry_secret_create" {
  description = "Create Docker registry pull secret"
  type        = bool
  default     = false
}

variable "docker_registry_config_json" {
  description = "Docker registry config JSON for pull secret"
  type        = string
  sensitive   = true
  default     = ""
}

# Values File Configuration
variable "cloudzero_values_file" {
  description = "Path to CloudZero values YAML file"
  type        = string
  default     = ""
}

# Deployment Configuration
variable "wait_for_deployment" {
  description = "Wait for deployment to complete"
  type        = bool
  default     = false
}

variable "helm_timeout" {
  description = "Helm operation timeout in seconds"
  type        = number
  default     = 300
}

variable "force_update" {
  description = "Force Helm release update"
  type        = bool
  default     = true
}

variable "replace" {
  description = "Replace the Helm release if it exists"
  type        = bool
  default     = false
}

variable "recreate_pods" {
  description = "Recreate pods on Helm release update"
  type        = bool
  default     = false
}

# Additional Azure Configuration
variable "azure_tenant_id" {
  description = "Azure tenant ID"
  type        = string
  default     = ""
}

variable "azure_resource_group" {
  description = "Azure resource group name"
  type        = string
  default     = ""
}

variable "azure_use_managed_identity" {
  description = "Use Azure managed identity for authentication"
  type        = bool
  default     = false
}

variable "azure_managed_identity_client_id" {
  description = "Azure managed identity client ID"
  type        = string
  default     = ""
}

# CloudZero Secret Configuration
variable "cloudzero_secret_name" {
  description = "Name of the CloudZero secret"
  type        = string
  default     = "cloudzero-secret"
}

variable "cloudzero_secret_create" {
  description = "Create CloudZero secret"
  type        = bool
  default     = true
}

# Agent Configuration
variable "agent_image_repository" {
  description = "CloudZero agent image repository"
  type        = string
  default     = "cloudzero/agent"
}

variable "agent_image_tag" {
  description = "CloudZero agent image tag"
  type        = string
  default     = "latest"
}

variable "agent_image_pull_policy" {
  description = "CloudZero agent image pull policy"
  type        = string
  default     = "IfNotPresent"
}

variable "agent_cpu_request" {
  description = "CloudZero agent CPU request"
  type        = string
  default     = "100m"
}

variable "agent_memory_request" {
  description = "CloudZero agent memory request"
  type        = string
  default     = "128Mi"
}

variable "agent_cpu_limit" {
  description = "CloudZero agent CPU limit"
  type        = string
  default     = "500m"
}

variable "agent_memory_limit" {
  description = "CloudZero agent memory limit"
  type        = string
  default     = "512Mi"
}

variable "agent_node_selector" {
  description = "CloudZero agent node selector"
  type        = map(string)
  default     = {}
}

variable "agent_tolerations" {
  description = "CloudZero agent tolerations"
  type        = list(any)
  default     = []
}

variable "agent_affinity" {
  description = "CloudZero agent affinity"
  type        = map(any)
  default     = {}
}


# Init Cert Job Configuration
variable "init_cert_job_enabled" {
  description = "Enable init certificate job"
  type        = bool
  default     = true
}

variable "init_cert_image_repository" {
  description = "Init cert job image repository"
  type        = string
  default     = "cloudzero/init-cert"
}

variable "init_cert_image_tag" {
  description = "Init cert job image tag"
  type        = string
  default     = "latest"
}

variable "init_cert_image_pull_policy" {
  description = "Init cert job image pull policy"
  type        = string
  default     = "IfNotPresent"
}

variable "init_cert_cpu_request" {
  description = "Init cert job CPU request"
  type        = string
  default     = "50m"
}

variable "init_cert_memory_request" {
  description = "Init cert job memory request"
  type        = string
  default     = "64Mi"
}

variable "init_cert_cpu_limit" {
  description = "Init cert job CPU limit"
  type        = string
  default     = "200m"
}

variable "init_cert_memory_limit" {
  description = "Init cert job memory limit"
  type        = string
  default     = "256Mi"
}

variable "init_cert_image_pull_secrets" {
  description = "Init cert job image pull secrets"
  type        = list(any)
  default     = []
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
  default     = "cloudzero-agent"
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

variable "rbac_rules" {
  description = "RBAC rules"
  type        = list(any)
  default     = []
}

# Security Configuration
variable "pod_run_as_non_root" {
  description = "Run pod as non-root user"
  type        = bool
  default     = true
}

variable "pod_run_as_user" {
  description = "Pod run as user ID"
  type        = number
  default     = 1000
}

variable "pod_run_as_group" {
  description = "Pod run as group ID"
  type        = number
  default     = 1000
}

variable "pod_fs_group" {
  description = "Pod filesystem group ID"
  type        = number
  default     = 1000
}

variable "container_allow_privilege_escalation" {
  description = "Allow privilege escalation"
  type        = bool
  default     = false
}

variable "container_read_only_root_filesystem" {
  description = "Read-only root filesystem"
  type        = bool
  default     = true
}

variable "container_run_as_non_root" {
  description = "Container run as non-root"
  type        = bool
  default     = true
}

variable "container_run_as_user" {
  description = "Container run as user ID"
  type        = number
  default     = 1000
}

variable "container_capabilities_add" {
  description = "Container capabilities to add"
  type        = list(string)
  default     = []
}

# Pod Disruption Budget
variable "pdb_enabled" {
  description = "Enable pod disruption budget"
  type        = bool
  default     = false
}

variable "pdb_min_available" {
  description = "Minimum available pods"
  type        = number
  default     = 1
}

variable "pdb_max_unavailable" {
  description = "Maximum unavailable pods"
  type        = number
  default     = 1
}

# Network Policy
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

variable "service_monitor_labels" {
  description = "Service monitor labels"
  type        = map(string)
  default     = {}
}

variable "service_monitor_interval" {
  description = "Service monitor scrape interval"
  type        = string
  default     = "30s"
}

variable "service_monitor_scrape_timeout" {
  description = "Service monitor scrape timeout"
  type        = string
  default     = "10s"
}

variable "prometheus_rule_enabled" {
  description = "Enable Prometheus rules"
  type        = bool
  default     = false
}

variable "prometheus_rule_labels" {
  description = "Prometheus rule labels"
  type        = map(string)
  default     = {}
}

variable "prometheus_rule_rules" {
  description = "Prometheus rule rules"
  type        = list(any)
  default     = []
}

# Logging Configuration
variable "log_level" {
  description = "Log level"
  type        = string
  default     = "info"
}

variable "log_format" {
  description = "Log format"
  type        = string
  default     = "json"
}

variable "log_output" {
  description = "Log output"
  type        = string
  default     = "stdout"
}

# Health Check Configuration
variable "health_check_enabled" {
  description = "Enable health checks"
  type        = bool
  default     = true
}

variable "health_check_initial_delay" {
  description = "Health check initial delay"
  type        = number
  default     = 30
}

variable "health_check_period" {
  description = "Health check period"
  type        = number
  default     = 10
}

variable "health_check_timeout" {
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

# Metrics Configuration
variable "metrics_enabled" {
  description = "Enable metrics"
  type        = bool
  default     = false
}

variable "metrics_port" {
  description = "Metrics port"
  type        = number
  default     = 8080
}

variable "metrics_path" {
  description = "Metrics path"
  type        = string
  default     = "/metrics"
}

variable "metrics_service_enabled" {
  description = "Enable metrics service"
  type        = bool
  default     = false
}

variable "metrics_service_type" {
  description = "Metrics service type"
  type        = string
  default     = "ClusterIP"
}

variable "metrics_service_port" {
  description = "Metrics service port"
  type        = number
  default     = 8080
}

variable "metrics_service_annotations" {
  description = "Metrics service annotations"
  type        = map(string)
  default     = {}
}

# Namespace Configuration
variable "namespace_create" {
  description = "Create namespace"
  type        = bool
  default     = true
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

# Cost Optimization Configuration
variable "cost_optimization_enabled" {
  description = "Enable cost optimization"
  type        = bool
  default     = true
}

variable "cost_recommendations_enabled" {
  description = "Enable cost recommendations"
  type        = bool
  default     = true
}

variable "cost_recommendations_frequency" {
  description = "Cost recommendations frequency"
  type        = string
  default     = "daily"
}

variable "cost_alerts_enabled" {
  description = "Enable cost alerts"
  type        = bool
  default     = true
}

variable "cost_alerts_thresholds" {
  description = "Cost alert thresholds"
  type        = map(any)
  default     = {}
}

# Data Collection Configuration
variable "data_collection_enabled" {
  description = "Enable data collection"
  type        = bool
  default     = true
}

variable "data_collection_frequency" {
  description = "Data collection frequency"
  type        = string
  default     = "5m"
}

variable "data_collection_retention" {
  description = "Data collection retention period"
  type        = string
  default     = "30d"
}

variable "data_collection_include_namespaces" {
  description = "Namespaces to include in data collection"
  type        = list(string)
  default     = []
}

variable "data_collection_exclude_namespaces" {
  description = "Namespaces to exclude from data collection"
  type        = list(string)
  default     = ["kube-system", "kube-public", "kube-node-lease"]
}

variable "data_collection_include_labels" {
  description = "Labels to include in data collection"
  type        = map(string)
  default     = {}
}

variable "data_collection_exclude_labels" {
  description = "Labels to exclude from data collection"
  type        = map(string)
  default     = {}
}

# Tags
variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}