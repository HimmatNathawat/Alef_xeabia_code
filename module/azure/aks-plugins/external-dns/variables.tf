# External DNS Module Variables

variable "external_dns_release_name" {
  description = "Name of the External DNS Helm release"
  type        = string
  default     = "external-dns"
}

variable "external_dns_repository" {
  description = "External DNS Helm repository URL"
  type        = string
  default     = "https://kubernetes-sigs.github.io/external-dns"
}

variable "external_dns_version" {
  description = "External DNS Helm chart version"
  type        = string
  default     = "1.14.5"
}

variable "namespace" {
  description = "Kubernetes namespace for External DNS"
  type        = string
  default     = "kube-system"
}

variable "create_namespace" {
  description = "Create namespace if it doesn't exist"
  type        = bool
  default     = false
}

variable "external_dns_values_file" {
  description = "Path to External DNS values file"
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

# Azure Configuration
variable "dns_provider" {
  description = "DNS provider (azure, aws, google, etc.)"
  type        = string
  default     = "azure"
}

variable "azure_resource_group_id" {
  description = "Azure resource group ID for the managed identity (required if create_workload_identity is true). Used for role assignments."
  type        = string
  default     = ""
}

variable "azure_resource_group_location" {
  description = "Azure resource group location for the managed identity (required if create_workload_identity is true)"
  type        = string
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

variable "dns_zone_azure_subscription_id" {
  description = "Azure subscription ID for the DNS zone"
  type        = string
  default     = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
}

variable "dns_zone_azure_resource_group" {
  description = "Azure resource group name for the DNS zone"
  type        = string
  default     = "global-shared"
}

variable "azure_use_managed_identity" {
  description = "Use Azure managed identity for authentication"
  type        = bool
  default     = true
}

variable "azure_managed_identity_client_id" {
  description = "Azure managed identity client ID"
  type        = string
  default     = ""
}

variable "azure_workload_identity_client_id" {
  description = "Azure workload identity client ID for service account annotation. If not provided and create_workload_identity is true, a new identity will be created."
  type        = string
  default     = ""
}

variable "use_workload_identity" {
  description = "Enable Azure workload identity for the service account"
  type        = bool
  default     = true
}

variable "create_workload_identity" {
  description = "Create a new Azure User Assigned Managed Identity for External DNS. If false, azure_workload_identity_client_id must be provided."
  type        = bool
  default     = true
}

variable "workload_identity_name" {
  description = "Name for the Azure User Assigned Managed Identity (only used if create_workload_identity is true)"
  type        = string
  default     = ""
}

variable "azure_dns_zone_id" {
  description = "Azure DNS Zone ID for role assignment. Required if create_workload_identity is true and assign_dns_zone_contributor_role is true."
  type        = string
}

variable "assign_resource_group_reader_role" {
  description = "Assign Reader role to the managed identity on the resource group containing the DNS zone"
  type        = bool
  default     = true
}

variable "aks_oidc_issuer_url" {
  description = "AKS cluster OIDC issuer URL (required for federated identity credential when using workload identity). Can be obtained from module.aks_cluster.oidc_issuer_url"
  type        = string
}

variable "create_azure_config_configmap" {
  description = "Create azure-config ConfigMap for Azure authentication"
  type        = bool
  default     = true
}

variable "azure_config_configmap_name" {
  description = "Name of the azure-config ConfigMap (deprecated: hardcoded to 'azure-config' in module)"
  type        = string
  default     = "azure-config"
}

# Domain Configuration
variable "domain_filters" {
  description = "Domain filters for External DNS"
  type        = list(string)
  default     = []
}

variable "txt_owner_id" {
  description = "TXT record owner ID"
  type        = string
  default     = ""
}

variable "sources" {
  description = "Sources to watch for DNS records"
  type        = list(string)
  default     = ["service", "ingress"]
}

variable "policy" {
  description = "DNS record management policy"
  type        = string
  default     = "upsert-only"
}

# Logging Configuration
variable "log_level" {
  description = "Log level for External DNS"
  type        = string
  default     = "info"
}

variable "log_format" {
  description = "Log format for External DNS"
  type        = string
  default     = "json"
}

# Resource Configuration
variable "cpu_limit" {
  description = "CPU limit for External DNS"
  type        = string
  default     = "100m"
}

variable "memory_limit" {
  description = "Memory limit for External DNS"
  type        = string
  default     = "128Mi"
}

variable "cpu_request" {
  description = "CPU request for External DNS"
  type        = string
  default     = "50m"
}

variable "memory_request" {
  description = "Memory request for External DNS"
  type        = string
  default     = "64Mi"
}

variable "replica_count" {
  description = "Number of External DNS replicas"
  type        = number
  default     = 1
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
  default     = "external-dns"
}

variable "service_account_annotations" {
  description = "Service account annotations"
  type        = map(string)
  default     = {}
}

# Security Configuration
variable "security_context_run_as_non_root" {
  description = "Run as non-root user in security context"
  type        = bool
  default     = true
}

variable "security_context_run_as_user" {
  description = "User ID for security context"
  type        = number
  default     = 65534
}

variable "security_context_fs_group" {
  description = "FS group for security context"
  type        = number
  default     = 65534
}

variable "pod_security_context_run_as_non_root" {
  description = "Run as non-root user in pod security context"
  type        = bool
  default     = true
}

variable "pod_security_context_run_as_user" {
  description = "User ID for pod security context"
  type        = number
  default     = 65534
}

variable "pod_security_context_fs_group" {
  description = "FS group for pod security context"
  type        = number
  default     = 65534
}

# Scheduling Configuration
variable "node_selector" {
  description = "Node selector for External DNS pods"
  type        = map(string)
  default     = {}
}

variable "tolerations" {
  description = "Tolerations for External DNS pods"
  type        = list(any)
  default     = []
}

variable "affinity" {
  description = "Affinity for External DNS pods"
  type        = map(any)
  default     = {}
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

# Service Configuration
variable "service_type" {
  description = "Service type"
  type        = string
  default     = "ClusterIP"
}

variable "service_port" {
  description = "Service port"
  type        = number
  default     = 7979
}

# RBAC Configuration
variable "rbac_create" {
  description = "Create RBAC resources"
  type        = bool
  default     = true
}

variable "rbac_api_version" {
  description = "RBAC API version"
  type        = string
  default     = "v1"
}

# Monitoring Configuration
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

# Additional Configuration
variable "extra_args" {
  description = "Extra arguments for External DNS"
  type        = list(string)
  default     = []
}

variable "env_vars" {
  description = "Environment variables for External DNS"
  type        = list(any)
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
  default     = 7979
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
  default     = 7979
}

variable "metrics_service_annotations" {
  description = "Metrics service annotations"
  type        = map(string)
  default     = {}
}

# Image Configuration
variable "image_repository" {
  description = "External DNS image repository"
  type        = string
  default     = "k8s.gcr.io/external-dns/external-dns"
}

variable "image_tag" {
  description = "External DNS image tag"
  type        = string
  default     = "v0.14.0"
}

variable "image_pull_policy" {
  description = "Image pull policy"
  type        = string
  default     = "IfNotPresent"
}

variable "image_pull_secrets" {
  description = "Image pull secrets"
  type        = list(any)
  default     = []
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

# Azure DNS Configuration
variable "azure_dns_enabled" {
  description = "Enable Azure DNS"
  type        = bool
  default     = true
}

variable "azure_dns_resource_group" {
  description = "Azure DNS resource group"
  type        = string
  default     = ""
}

variable "azure_dns_subscription_id" {
  description = "Azure DNS subscription ID"
  type        = string
  default     = ""
}

variable "azure_dns_tenant_id" {
  description = "Azure DNS tenant ID"
  type        = string
  default     = ""
}

variable "azure_dns_use_managed_identity" {
  description = "Use managed identity for Azure DNS"
  type        = bool
  default     = true
}

variable "azure_dns_managed_identity_client_id" {
  description = "Azure DNS managed identity client ID"
  type        = string
  default     = ""
}

# DNS Provider Configuration
variable "dns_provider_name" {
  description = "DNS provider name"
  type        = string
  default     = "azure"
}

variable "dns_provider_config" {
  description = "DNS provider configuration"
  type        = map(any)
  default     = {}
}

# Sync Configuration
variable "sync_enabled" {
  description = "Enable sync"
  type        = bool
  default     = true
}

variable "sync_interval" {
  description = "Sync interval"
  type        = string
  default     = "1m"
}

variable "sync_timeout" {
  description = "Sync timeout"
  type        = string
  default     = "30s"
}

# Debug Configuration
variable "dry_run" {
  description = "Enable dry run mode"
  type        = bool
  default     = false
}

variable "debug_enabled" {
  description = "Enable debug mode"
  type        = bool
  default     = false
}

variable "verbose_enabled" {
  description = "Enable verbose mode"
  type        = bool
  default     = false
}

# Registry Configuration
variable "registry_txt_prefix" {
  description = "Registry TXT prefix"
  type        = string
  default     = ""
}

variable "registry_txt_suffix" {
  description = "Registry TXT suffix"
  type        = string
  default     = ""
}

variable "registry_owner_id" {
  description = "Registry owner ID"
  type        = string
  default     = ""
}

# Filter Configuration
variable "annotation_filters" {
  description = "Annotation filters"
  type        = list(string)
  default     = []
}

variable "label_filters" {
  description = "Label filters"
  type        = list(string)
  default     = []
}

variable "zone_filters" {
  description = "Zone filters"
  type        = list(string)
  default     = []
}

variable "exclude_domains" {
  description = "Domains to exclude"
  type        = list(string)
  default     = []
}

variable "include_domains" {
  description = "Domains to include"
  type        = list(string)
  default     = []
}

# FQDN Configuration
variable "fqdn_template" {
  description = "FQDN template"
  type        = string
  default     = ""
}

variable "combine_fqdn_annotation" {
  description = "Combine FQDN annotation"
  type        = bool
  default     = false
}

variable "ignore_hostname_annotation" {
  description = "Ignore hostname annotation"
  type        = bool
  default     = false
}

variable "ignore_ingress_tls_secret" {
  description = "Ignore ingress TLS secret"
  type        = bool
  default     = false
}

# Compatibility Configuration
variable "compatibility_kops" {
  description = "Kops compatibility"
  type        = bool
  default     = false
}

variable "compatibility_istio" {
  description = "Istio compatibility"
  type        = bool
  default     = false
}

variable "compatibility_knative" {
  description = "Knative compatibility"
  type        = bool
  default     = false
}

variable "compatibility_kong" {
  description = "Kong compatibility"
  type        = bool
  default     = false
}

variable "compatibility_traefik" {
  description = "Traefik compatibility"
  type        = bool
  default     = false
}

# Tags
variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
