# Kyverno Module Variables for Azure AKS

# Installation Control
variable "install_kyverno" {
  description = "Whether to install Kyverno"
  type        = bool
  default     = false
}

variable "install_policies" {
  description = "Whether to install Kyverno policies"
  type        = bool
  default     = true
}

variable "enable_notation_azure" {
  description = "Enable Azure Notation for image verification"
  type        = bool
  default     = false
}

variable "create_azure_notation_tls_secret" {
  description = "Create TLS secrets for the Azure Notation service"
  type        = bool
  default     = false
}

variable "azure_notation_tls_cert" {
  description = "Base64 encoded TLS certificate for the Azure Notation service (tls.crt)"
  type        = string
  default     = ""
}

variable "azure_notation_tls_key" {
  description = "Base64 encoded TLS private key for the Azure Notation service (tls.key)"
  type        = string
  default     = ""
}

variable "azure_notation_tls_ca_cert" {
  description = "Base64 encoded CA certificate for the Azure Notation service (tls.crt). Defaults to azure_notation_tls_cert when empty."
  type        = string
  default     = ""
}

# AKS Configuration
variable "cluster_name" {
  description = "AKS cluster name"
  type        = string
}

variable "resource_group_name" {
  description = "AKS resource group name"
  type        = string
}

variable "aks_cluster_dependency" {
  description = "Cluster dependency for module ordering"
  type        = any
}

# Kyverno Configuration
variable "namespace" {
  description = "Namespace where Kyverno will be deployed"
  type        = string
  default     = "kyverno"
}

variable "namespace_create" {
  description = "Whether to create the namespace"
  type        = bool
  default     = true
}

variable "kyverno_chart_version" {
  description = "Kyverno Helm chart version"
  type        = string
  default     = "3.1.4"
}

variable "kyverno_policies_chart_version" {
  description = "Kyverno Policies Helm chart version"
  type        = string
  default     = "3.1.4"
}

# Custom Values Files
variable "custom_values_file" {
  description = "Optional custom values file for Kyverno"
  type        = string
  default     = ""
}

variable "custom_policies_values_file" {
  description = "Optional custom values file for Kyverno Policies"
  type        = string
  default     = ""
}

variable "custom_trust_policy_file" {
  description = "Path to custom Trust Policy file (.yaml or .tpl)"
  type        = string
  default     = ""
}

variable "custom_azure_notation_sa_file" {
  description = "Path to custom Azure Notation Service Account file (.yaml or .tpl)"
  type        = string
  default     = ""
}

variable "custom_azure_notation_file" {
  description = "Path to custom Azure Notation main file (.yaml or .tpl)"
  type        = string
  default     = ""
}

variable "custom_trust_store_file" {
  description = "Path to custom Trust Store file (.yaml or .tpl)"
  type        = string
  default     = ""
}

# Azure Notation Configuration
variable "azure_notation_namespace" {
  description = "Namespace for Azure Notation resources"
  type        = string
  default     = ""
}

# Policy Configuration (used in policies template)
variable "allowed_registries" {
  description = "List of allowed container registries for image policy"
  type        = list(string)
  default     = []
}

variable "namespaces_ignored" {
  description = "Namespaces to ignore by policies"
  type        = list(string)
  default     = ["kube-system", "kube-public", "kube-node-lease", "kyverno", "flux-system", "external-secrets"]
}

# Tags
variable "tags" {
  description = "Tags for Kyverno resources"
  type        = map(string)
  default     = {}
}

# Azure Notation Variables (only needed if using templates, not custom YAML files)
# These are kept for backward compatibility but not used when custom YAML files are provided
variable "azure_notation_sa_name" {
  description = "ServiceAccount name for Azure Notation"
  type        = string
  default     = ""
}

variable "azure_notation_sa_namespace" {
  description = "Namespace for the Azure Notation ServiceAccount"
  type        = string
  default     = ""
}

variable "azure_notation_sa_client_id" {
  description = "Workload Identity Client ID annotated on the ServiceAccount"
  type        = string
  default     = ""
}

variable "azure_notation_sa_workload_identity_use" {
  description = "Whether to use workload identity on the ServiceAccount"
  type        = string
  default     = ""
}

variable "azure_notation_cluster_role_name" {
  description = "Azure notation cluster role name"
  type        = string
  default     = "kyverno-notation-azure-clusterrole"
}

variable "azure_notation_cluster_role_binding_name" {
  description = "Azure notation cluster role binding name"
  type        = string
  default     = "kyverno-notation-azure-clusterrolebinding"
}

variable "azure_notation_token_review_cluster_role_binding_name" {
  description = "Azure notation token review cluster role binding name"
  type        = string
  default     = "kyverno-notation-azure-token-review-clusterrolebinding"
}

variable "azure_notation_role_name" {
  description = "Azure notation role name"
  type        = string
  default     = "kyverno-notation-azure-role"
}

variable "azure_notation_role_binding_name" {
  description = "Azure notation role binding name"
  type        = string
  default     = "kyverno-notation-azure-rolebinding"
}

variable "azure_notation_deployment_name" {
  description = "Azure notation deployment name"
  type        = string
  default     = "kyverno-notation-azure"
}

variable "azure_notation_service_name" {
  description = "Azure notation service name"
  type        = string
  default     = "svc"
}

variable "azure_notation_configmap_name" {
  description = "Azure notation configmap name"
  type        = string
  default     = "notation-plugin-config"
}

variable "azure_notation_configmap_debug" {
  description = "Azure notation configmap debug"
  type        = string
  default     = "false"
}

variable "azure_notation_cache_max_size" {
  description = "Azure notation cache max size"
  type        = number
  default     = 2000
}

variable "azure_notation_cache_ttl_duration_seconds" {
  description = "Azure notation cache TTL duration in seconds"
  type        = number
  default     = 7200
}

variable "azure_notation_progress_deadline_seconds" {
  description = "Azure notation progress deadline in seconds"
  type        = number
  default     = 600
}

variable "azure_notation_replicas" {
  description = "Azure notation replicas"
  type        = number
  default     = 1
}

variable "azure_notation_revision_history_limit" {
  description = "Azure notation revision history limit"
  type        = number
  default     = 10
}

variable "azure_notation_rolling_update_max_surge" {
  description = "Azure notation rolling update max surge"
  type        = string
  default     = "25%"
}

variable "azure_notation_rolling_update_max_unavailable" {
  description = "Azure notation rolling update max unavailable"
  type        = string
  default     = "25%"
}

variable "azure_notation_termination_grace_period_seconds" {
  description = "Azure notation termination grace period in seconds"
  type        = number
  default     = 5
}

variable "azure_notation_security_context_run_as_non_root" {
  description = "Azure notation security context run as non root"
  type        = bool
  default     = true
}

variable "azure_notation_image" {
  description = "Azure notation image"
  type        = string
  default     = "ghcr.io/nirmata/kyverno-notation-azure:latest"
}

variable "azure_notation_image_pull_policy" {
  description = "Azure notation image pull policy"
  type        = string
  default     = "Always"
}

variable "azure_notation_memory_limit" {
  description = "Azure notation memory limit"
  type        = string
  default     = "512Mi"
}

variable "azure_notation_memory_request" {
  description = "Azure notation memory request"
  type        = string
  default     = "32Mi"
}

variable "azure_notation_cpu_request" {
  description = "Azure notation CPU request"
  type        = string
  default     = "100m"
}

variable "azure_notation_health_port" {
  description = "Azure notation health port"
  type        = number
  default     = 9443
}

variable "azure_notation_liveness_probe_initial_delay_seconds" {
  description = "Azure notation liveness probe initial delay in seconds"
  type        = number
  default     = 30
}

variable "azure_notation_liveness_probe_period_seconds" {
  description = "Azure notation liveness probe period in seconds"
  type        = number
  default     = 10
}

variable "azure_notation_liveness_probe_timeout_seconds" {
  description = "Azure notation liveness probe timeout in seconds"
  type        = number
  default     = 5
}

variable "azure_notation_liveness_probe_success_threshold" {
  description = "Azure notation liveness probe success threshold"
  type        = number
  default     = 1
}

variable "azure_notation_liveness_probe_failure_threshold" {
  description = "Azure notation liveness probe failure threshold"
  type        = number
  default     = 3
}

variable "azure_notation_readiness_probe_initial_delay_seconds" {
  description = "Azure notation readiness probe initial delay in seconds"
  type        = number
  default     = 10
}

variable "azure_notation_readiness_probe_period_seconds" {
  description = "Azure notation readiness probe period in seconds"
  type        = number
  default     = 5
}

variable "azure_notation_readiness_probe_timeout_seconds" {
  description = "Azure notation readiness probe timeout in seconds"
  type        = number
  default     = 3
}

variable "azure_notation_readiness_probe_success_threshold" {
  description = "Azure notation readiness probe success threshold"
  type        = number
  default     = 1
}

variable "azure_notation_readiness_probe_failure_threshold" {
  description = "Azure notation readiness probe failure threshold"
  type        = number
  default     = 3
}

variable "azure_notation_security_context_run_as_user" {
  description = "Azure notation security context run as user"
  type        = number
  default     = 2000
}

variable "azure_notation_security_context_run_as_group" {
  description = "Azure notation security context run as group"
  type        = number
  default     = 3000
}

variable "azure_notation_security_context_allow_privilege_escalation" {
  description = "Azure notation security context allow privilege escalation"
  type        = bool
  default     = false
}

variable "azure_notation_security_context_read_only_root_filesystem" {
  description = "Azure notation security context read only root filesystem"
  type        = bool
  default     = true
}

variable "azure_notation_dir" {
  description = "Azure notation directory"
  type        = string
  default     = "/notation"
}

variable "azure_notation_default_trust_policy" {
  description = "Azure notation default trust policy"
  type        = string
  default     = "aws-signer-trust-policy"
}

variable "azure_notation_mount_path" {
  description = "Azure notation mount path"
  type        = string
  default     = "/notation"
}

variable "azure_notation_aws_region" {
  description = "Azure notation AWS region"
  type        = string
  default     = "us-west-2"
}

variable "azure_notation_service_port" {
  description = "Azure notation service port"
  type        = number
  default     = 443
}

variable "azure_notation_service_target_port" {
  description = "Azure notation service target port"
  type        = number
  default     = 9443
}

variable "azure_notation_service_account_name" {
  description = "Azure notation service account name"
  type        = string
  default     = "kyverno-notation-azure"
}

# Trust Policy Configuration
variable "trust_policy_name" {
  description = "Trust policy name"
  type        = string
  default     = "tp-azure-alef"
}

variable "trust_policy_namespace" {
  description = "Namespace for the TrustPolicy resource"
  type        = string
  default     = ""
}

variable "azure_signer_trust_policy_name" {
  description = "Azure signer trust policy name"
  type        = string
  default     = "azure-signer-tp"
}

variable "trust_policy_registry_scopes" {
  description = "Trust policy registry scopes"
  type        = list(string)
  default     = ["*"]
}

variable "trust_policy_signature_verification_level" {
  description = "Trust policy signature verification level"
  type        = string
  default     = "strict"
}

variable "azure_signer_trust_store_name" {
  description = "Azure signer trust store name"
  type        = string
  default     = "azure-signer-ts"
}

variable "trusted_identities" {
  description = "Trusted identities"
  type        = list(string)
  default     = []
}

variable "trust_policy_version" {
  description = "Trust policy version"
  type        = string
  default     = "1.0"
}

# Trust Store Configuration
variable "trust_store_name" {
  description = "Trust store name"
  type        = string
  default     = "azure-signer-ts"
}

variable "trust_store_namespace" {
  description = "Namespace for the TrustStore resource"
  type        = string
  default     = ""
}

variable "trust_store_ca_bundle" {
  description = "Trust store CA bundle"
  type        = string
  default     = ""
}

variable "trust_store_type" {
  description = "Trust store type"
  type        = string
  default     = "signingAuthority"
}

# Kyverno Policy Resources Configuration
variable "create_baseimages_configmap" {
  description = "Whether to create the baseimages ConfigMap for allowed-base-images policy"
  type        = bool
  default     = false
}

variable "baseimages_allowed_list" {
  description = "List of allowed base images (will be converted to JSON array format)"
  type        = list(string)
  default     = []
}

variable "baseimages_configmap_file" {
  description = "Path to a file containing the baseimages ConfigMap JSON data (alternative to baseimages_allowed_list)"
  type        = string
  default     = ""
}

variable "create_image_signing_secret" {
  description = "Whether to create the image-signing-public-key Secret for check-images policy"
  type        = bool
  default     = false
}

variable "image_signing_public_key" {
  description = "Public key for image signing verification (PEM format). Should be the public key extracted from certificate."
  type        = string
  default     = ""
  sensitive   = true
}

variable "image_signing_certificate" {
  description = "Certificate for image signing (alternative to public key). Will extract public key from certificate."
  type        = string
  default     = ""
  sensitive   = true
}

# Federated Identity Credentials for Workload Identity
variable "create_federated_identity_credentials" {
  description = "Whether to create federated identity credentials for Kyverno controllers"
  type        = bool
  default     = false
}

variable "aks_oidc_issuer_url" {
  description = "OIDC issuer URL for the AKS cluster (required for federated identity credentials)"
  type        = string
  default     = ""
}

variable "managed_identity_client_id" {
  description = "Client ID of the managed identity to use for federated identity credentials"
  type        = string
  default     = ""
}

variable "managed_identity_resource_id" {
  description = "Resource ID of the managed identity to use for federated identity credentials (alternative to client_id)"
  type        = string
  default     = ""
}

