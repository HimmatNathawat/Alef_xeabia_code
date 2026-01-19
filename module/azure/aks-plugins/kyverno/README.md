# Kyverno Module

This Terraform module deploys Kyverno, a policy engine designed for Kubernetes, on Azure Kubernetes Service (AKS). Kyverno allows you to manage policies as Kubernetes resources and provides policy validation, mutation, and generation capabilities. The module also includes optional Azure Notation integration for image verification and custom policy templates.

## Features

- **Policy Engine**: Deploy Kyverno policy engine with configurable components
- **Azure Notation Integration**: Optional Azure Notation service for image verification
- **Custom Policies**: Pre-configured security and best practice policies
- **Trust Policy Management**: Support for image signing and verification policies
- **Webhook Support**: Admission control webhooks for policy enforcement
- **Monitoring Ready**: Prometheus metrics and service monitor support
- **Security-First Design**: Implements security best practices and RBAC

## Architecture

The module creates the following Kubernetes resources:

- **Kyverno Helm Release**: Main policy engine deployment
- **Kyverno Policies Helm Release**: Optional policy package
- **Azure Notation Service**: Optional image verification service
- **Trust Policies**: Image signing verification policies
- **Trust Stores**: Certificate authority configurations
- **RBAC**: Role-based access control for all components

## Usage

```hcl
module "kyverno" {
  source = "./modules/azure/aks-plugins/kyverno"

  # Basic Configuration
  install_kyverno = true
  cluster_name   = "my-aks-cluster"
  resource_group_name = "my-resource-group"
  namespace      = "kyverno"
  
  # Policy Configuration
  install_policies = true
  validationFailureAction = "Audit"
  
  # Azure Integration
  acr_endpoint = "myregistry.azurecr.io"
  enable_notation_azure = true
  azure_workload_identity_client_id = "your-client-id"
  
  # Dependencies
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id

  tags = {
    Environment = "production"
    Team        = "platform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|----------|---------|
| `install_kyverno` | Whether to install Kyverno | `bool` | No | `false` |
| `install_policies` | Whether to install Kyverno policies | `bool` | No | `true` |
| `enable_notation_azure` | Enable Azure Notation for image verification | `bool` | No | `false` |
| `cluster_name` | AKS cluster name | `string` | Yes | - |
| `resource_group_name` | AKS resource group name | `string` | Yes | - |
| `aks_cluster_dependency` | Cluster dependency for module ordering | `any` | Yes | - |
| `namespace` | Namespace where Kyverno will be deployed | `string` | No | `"kyverno"` |
| `kyverno_chart_version` | Kyverno Helm chart version | `string` | No | `"3.1.4"` |
| `kyverno_policies_chart_version` | Kyverno Policies Helm chart version | `string` | No | `"3.1.4"` |
| `custom_values_file` | Optional custom values file for Kyverno | `string` | No | `""` |
| `custom_policies_values_file` | Optional custom values file for Kyverno Policies | `string` | No | `""` |
| `allowed_registries` | List of allowed container registries for image policy | `list(string)` | No | `[]` |
| `validationFailureAction` | Action on validation failure (audit or enforce) | `string` | No | `"Audit"` |
| `namespaces_ignored` | Namespaces to ignore by policies | `list(string)` | No | `["kube-system", "kyverno", "kube-node-lease", "kube-public"]` |
| `acr_endpoint` | Azure Container Registry endpoint | `string` | No | `""` |
| `azure_workload_identity_client_id` | Azure Workload Identity Client ID for Notation | `string` | No | `""` |
| `azure_signer_id` | Azure signer ID for image verification | `string` | No | `""` |
| `admission_controller_replicas` | Number of admission controller replicas | `number` | No | `3` |
| `admission_controller_readiness_probe_period_seconds` | Admission controller readiness probe period | `number` | No | `300` |
| `admission_controller_readiness_probe_timeout_seconds` | Admission controller readiness probe timeout | `number` | No | `60` |
| `admission_controller_memory_limit` | Admission controller memory limit | `string` | No | `"1024Mi"` |
| `admission_controller_cpu_limit` | Admission controller CPU limit | `string` | No | `"1000m"` |
| `admission_controller_memory_request` | Admission controller memory request | `string` | No | `"512Mi"` |
| `admission_controller_cpu_request` | Admission controller CPU request | `string` | No | `"500m"` |
| `admission_controller_client_rate_limit_burst` | Admission controller client rate limit burst | `string` | No | `"2000"` |
| `admission_controller_client_rate_limit_qps` | Admission controller client rate limit QPS | `string` | No | `"2000"` |
| `background_controller_replicas` | Number of background controller replicas | `number` | No | `2` |
| `background_controller_memory_limit` | Background controller memory limit | `string` | No | `"512Mi"` |
| `background_controller_cpu_limit` | Background controller CPU limit | `string` | No | `"500m"` |
| `background_controller_memory_request` | Background controller memory request | `string` | No | `"256Mi"` |
| `background_controller_cpu_request` | Background controller CPU request | `string` | No | `"250m"` |
| `cleanup_controller_replicas` | Number of cleanup controller replicas | `number` | No | `2` |
| `cleanup_controller_memory_limit` | Cleanup controller memory limit | `string` | No | `"512Mi"` |
| `cleanup_controller_cpu_limit` | Cleanup controller CPU limit | `string` | No | `"500m"` |
| `cleanup_controller_memory_request` | Cleanup controller memory request | `string` | No | `"256Mi"` |
| `cleanup_controller_cpu_request` | Cleanup controller CPU request | `string` | No | `"250m"` |
| `reports_controller_replicas` | Number of reports controller replicas | `number` | No | `2` |
| `reports_controller_memory_limit` | Reports controller memory limit | `string` | No | `"1024Mi"` |
| `reports_controller_cpu_limit` | Reports controller CPU limit | `string` | No | `"1000m"` |
| `reports_controller_memory_request` | Reports controller memory request | `string` | No | `"512Mi"` |
| `reports_controller_cpu_request` | Reports controller CPU request | `string` | No | `"500m"` |
| `security_context_run_as_non_root` | Run as non-root in security context | `bool` | No | `true` |
| `security_context_run_as_user` | User ID for security context | `number` | No | `1000` |
| `security_context_run_as_group` | Group ID for security context | `number` | No | `1000` |
| `security_context_fs_group` | FS group for security context | `number` | No | `1000` |
| `pod_security_context_run_as_non_root` | Run as non-root in pod security context | `bool` | No | `true` |
| `pod_security_context_run_as_user` | User ID for pod security context | `number` | No | `1000` |
| `pod_security_context_run_as_group` | Group ID for pod security context | `number` | No | `1000` |
| `pod_security_context_fs_group` | FS group for pod security context | `number` | No | `1000` |
| `service_account_create` | Create service account | `bool` | No | `true` |
| `service_account_name` | Service account name | `string` | No | `"kyverno"` |
| `service_account_annotations` | Service account annotations | `map(string)` | No | `{}` |
| `rbac_create` | Create RBAC resources | `bool` | No | `true` |
| `network_policy_enabled` | Enable network policy | `bool` | No | `false` |
| `pod_disruption_budget_enabled` | Enable pod disruption budget | `bool` | No | `false` |
| `pod_disruption_budget_min_available` | Minimum available pods for PDB | `number` | No | `1` |
| `metrics_enabled` | Enable metrics | `bool` | No | `false` |
| `metrics_service_monitor_enabled` | Enable metrics service monitor | `bool` | No | `false` |
| `metrics_service_monitor_namespace` | Metrics service monitor namespace | `string` | No | `""` |
| `metrics_service_monitor_labels` | Metrics service monitor labels | `map(string)` | No | `{}` |
| `webhook_timeout_seconds` | Webhook timeout in seconds | `number` | No | `30` |
| `webhook_failure_policy` | Webhook failure policy | `string` | No | `"Fail"` |
| `resource_validation_enabled` | Enable resource validation | `bool` | No | `true` |
| `background_scan_enabled` | Enable background scan | `bool` | No | `true` |
| `background_scan_interval` | Background scan interval | `string` | No | `"1h"` |
| `image_verification_enabled` | Enable image verification | `bool` | No | `true` |
| `policy_exceptions_enabled` | Enable policy exceptions | `bool` | No | `true` |
| `generate_policy_enabled` | Enable generate policy | `bool` | No | `true` |
| `mutate_policy_enabled` | Enable mutate policy | `bool` | No | `true` |
| `validate_policy_enabled` | Enable validate policy | `bool` | No | `true` |
| `verify_images_policy_enabled` | Enable verify images policy | `bool` | No | `true` |
| `namespace_labels` | Namespace labels | `map(string)` | No | `{}` |
| `pod_labels` | Pod labels | `map(string)` | No | `{}` |
| `pod_annotations` | Pod annotations | `map(string)` | No | `{}` |
| `node_selector` | Node selector for pods | `map(string)` | No | `{}` |
| `tolerations` | Tolerations for pods | `list(any)` | No | `[]` |
| `affinity` | Affinity for pods | `map(any)` | No | `{}` |
| `priority_class_name` | Priority class name for pods | `string` | No | `""` |
| `image_repository` | Image repository | `string` | No | `"ghcr.io/kyverno/kyverno"` |
| `image_tag` | Image tag | `string` | No | `""` |
| `image_pull_policy` | Image pull policy | `string` | No | `"IfNotPresent"` |
| `image_pull_secrets` | Image pull secrets | `list(any)` | No | `[]` |
| `extra_volumes` | Extra volumes for pods | `list(any)` | No | `[]` |
| `extra_volume_mounts` | Extra volume mounts for containers | `list(any)` | No | `[]` |
| `extra_env` | Extra environment variables | `list(any)` | No | `[]` |
| `extra_args` | Extra arguments for containers | `list(any)` | No | `[]` |
| `log_level` | Log level | `string` | No | `"info"` |
| `debug_enabled` | Enable debug mode | `bool` | No | `false` |
| `verbose_enabled` | Enable verbose mode | `bool` | No | `false` |
| `resource_filters` | Resource filters | `list(any)` | No | `[]` |
| `exclude_group_role` | Exclude group role | `list(string)` | No | `[]` |
| `exclude_username` | Exclude username | `list(string)` | No | `[]` |
| `exclude_resource_name` | Exclude resource name | `list(string)` | No | `[]` |
| `exclude_resource_namespace` | Exclude resource namespace | `list(string)` | No | `[]` |
| `helm_release_name` | Helm release name | `string` | No | `"kyverno"` |
| `kyverno_repository` | Kyverno Helm repository | `string` | No | `"https://kyverno.github.io/kyverno/"` |
| `helm_timeout` | Helm timeout in seconds | `number` | No | `600` |
| `helm_wait` | Wait for Helm deployment | `bool` | No | `true` |
| `helm_force_update` | Force update Helm release | `bool` | No | `false` |
| `helm_recreate_pods` | Recreate pods during Helm update | `bool` | No | `false` |
| `namespace_create` | Create namespace | `bool` | No | `true` |
| `namespace_annotations` | Namespace annotations | `map(string)` | No | `{}` |
| `azure_enabled` | Enable Azure features | `bool` | No | `true` |
| `azure_workload_identity_enabled` | Enable Azure workload identity | `bool` | No | `false` |
| `azure_workload_identity_tenant_id` | Azure workload identity tenant ID | `string` | No | `""` |
| `azure_workload_identity_subscription_id` | Azure workload identity subscription ID | `string` | No | `""` |
| `acr_enabled` | Enable ACR features | `bool` | No | `false` |
| `acr_username` | ACR username | `string` | No | `""` |
| `acr_password` | ACR password | `string` | No | `""` |
| `notation_enabled` | Enable notation features | `bool` | No | `false` |
| `notation_azure_enabled` | Enable Azure notation | `bool` | No | `false` |
| `notation_trust_policy` | Notation trust policy | `string` | No | `"tp-azure-alef"` |
| `notation_trust_store` | Notation trust store | `string` | No | `"azure-signer-ts"` |
| `policies_enabled` | Enable policies | `bool` | No | `true` |
| `policies_webhook_timeout_seconds` | Policies webhook timeout in seconds | `number` | No | `30` |
| `custom_policies` | Custom policies | `list(any)` | No | `[]` |
| `monitoring_enabled` | Enable monitoring | `bool` | No | `false` |
| `prometheus_enabled` | Enable Prometheus | `bool` | No | `false` |
| `prometheus_service_monitor_enabled` | Enable Prometheus service monitor | `bool` | No | `false` |
| `prometheus_service_monitor_namespace` | Prometheus service monitor namespace | `string` | No | `""` |
| `prometheus_service_monitor_labels` | Prometheus service monitor labels | `map(string)` | No | `{}` |
| `prometheus_service_monitor_interval` | Prometheus service monitor interval | `string` | No | `"30s"` |
| `prometheus_service_monitor_scrape_timeout` | Prometheus service monitor scrape timeout | `string` | No | `"10s"` |
| `health_check_enabled` | Enable health checks | `bool` | No | `true` |
| `health_check_initial_delay_seconds` | Health check initial delay in seconds | `number` | No | `30` |
| `health_check_period_seconds` | Health check period in seconds | `number` | No | `10` |
| `health_check_timeout_seconds` | Health check timeout in seconds | `number` | No | `5` |
| `health_check_failure_threshold` | Health check failure threshold | `number` | No | `3` |
| `health_check_success_threshold` | Health check success threshold | `number` | No | `1` |
| `liveness_probe_enabled` | Enable liveness probe | `bool` | No | `true` |
| `liveness_probe_initial_delay_seconds` | Liveness probe initial delay in seconds | `number` | No | `30` |
| `liveness_probe_period_seconds` | Liveness probe period in seconds | `number` | No | `10` |
| `liveness_probe_timeout_seconds` | Liveness probe timeout in seconds | `number` | No | `5` |
| `liveness_probe_failure_threshold` | Liveness probe failure threshold | `number` | No | `3` |
| `liveness_probe_success_threshold` | Liveness probe success threshold | `number` | No | `1` |
| `readiness_probe_enabled` | Enable readiness probe | `bool` | No | `true` |
| `readiness_probe_initial_delay_seconds` | Readiness probe initial delay in seconds | `number` | No | `10` |
| `readiness_probe_period_seconds` | Readiness probe period in seconds | `number` | No | `5` |
| `readiness_probe_timeout_seconds` | Readiness probe timeout in seconds | `number` | No | `3` |
| `readiness_probe_failure_threshold` | Readiness probe failure threshold | `number` | No | `3` |
| `readiness_probe_success_threshold` | Readiness probe success threshold | `number` | No | `1` |
| `pod_security_standard` | Pod security standard | `string` | No | `"custom"` |
| `kubernetes_version` | Kubernetes version | `string` | No | `"1.28"` |
| `kyverno_version` | Kyverno version | `string` | No | `"3.1.0"` |
| `base_images_policy_severity` | Base images policy severity | `string` | No | `"medium"` |
| `base_images_policy_admission` | Base images policy admission | `bool` | No | `true` |
| `base_images_policy_background` | Base images policy background | `bool` | No | `true` |
| `base_images_configmap_name` | Base images configmap name | `string` | No | `"baseimages"` |
| `base_images_configmap_namespace` | Base images configmap namespace | `string` | No | `"kyverno"` |
| `excluded_namespaces` | Excluded namespaces | `list(string)` | No | `["kube-system", "kube-public", "kube-node-lease", "kyverno", "flux-system", "external-secrets"]` |
| `base_images_skip_background_requests` | Base images skip background requests | `bool` | No | `true` |
| `base_images_policy_message` | Base images policy message | `string` | No | `"This container image's base is not in the approved list. Currently in Audit mode - enforcement will be enabled in future."` |
| `base_images_webhook_timeout_seconds` | Base images webhook timeout in seconds | `number` | No | `30` |
| `azure_notation_policy_severity` | Azure notation policy severity | `string` | No | `"high"` |
| `azure_notation_policy_admission` | Azure notation policy admission | `bool` | No | `true` |
| `azure_notation_policy_background` | Azure notation policy background | `bool` | No | `true` |
| `azure_notation_namespace` | Azure notation namespace | `string` | No | `"kyverno-notation-azure"` |
| `azure_notation_trust_policy` | Azure notation trust policy | `string` | No | `"tp-azure-alef"` |
| `azure_notation_excluded_namespaces` | Azure notation excluded namespaces | `list(string)` | No | `["kube-system", "kube-public", "kube-node-lease", "kyverno", "flux-system", "external-secrets"]` |
| `azure_notation_skip_background_requests` | Azure notation skip background requests | `bool` | No | `true` |
| `azure_notation_policy_message` | Azure notation policy message | `string` | No | `"Image verification failed - image must be signed with Azure trusted signer"` |
| `azure_notation_webhook_timeout_seconds` | Azure notation webhook timeout in seconds | `number` | No | `30` |
| `resource_limits_policy_severity` | Resource limits policy severity | `string` | No | `"medium"` |
| `resource_limits_policy_admission` | Resource limits policy admission | `bool` | No | `true` |
| `resource_limits_policy_background` | Resource limits policy background | `bool` | No | `true` |
| `resource_limits_webhook_timeout_seconds` | Resource limits webhook timeout in seconds | `number` | No | `30` |
| `security_context_policy_severity` | Security context policy severity | `string` | No | `"high"` |
| `security_context_policy_admission` | Security context policy admission | `bool` | No | `true` |
| `security_context_policy_background` | Security context policy background | `bool` | No | `true` |
| `security_context_webhook_timeout_seconds` | Security context webhook timeout in seconds | `number` | No | `30` |
| `image_pull_policy_severity` | Image pull policy severity | `string` | No | `"low"` |
| `image_pull_policy_admission` | Image pull policy admission | `bool` | No | `true` |
| `image_pull_policy_background` | Image pull policy background | `bool` | No | `true` |
| `image_pull_webhook_timeout_seconds` | Image pull webhook timeout in seconds | `number` | No | `30` |
| `azure_notation_service_account_name` | Azure notation service account name | `string` | No | `"kyverno-notation-azure"` |
| `azure_workload_identity_use` | Azure workload identity use | `string` | No | `"true"` |
| `azure_notation_cluster_role_name` | Azure notation cluster role name | `string` | No | `"kyverno-notation-azure-clusterrole"` |
| `azure_notation_cluster_role_binding_name` | Azure notation cluster role binding name | `string` | No | `"kyverno-notation-azure-clusterrolebinding"` |
| `azure_notation_token_review_cluster_role_binding_name` | Azure notation token review cluster role binding name | `string` | No | `"kyverno-notation-azure-token-review-clusterrolebinding"` |
| `azure_notation_role_name` | Azure notation role name | `string` | No | `"kyverno-notation-azure-role"` |
| `azure_notation_role_binding_name` | Azure notation role binding name | `string` | No | `"kyverno-notation-azure-rolebinding"` |
| `azure_notation_deployment_name` | Azure notation deployment name | `string` | No | `"kyverno-notation-azure"` |
| `azure_notation_progress_deadline_seconds` | Azure notation progress deadline in seconds | `number` | No | `600` |
| `azure_notation_replicas` | Azure notation replicas | `number` | No | `1` |
| `azure_notation_revision_history_limit` | Azure notation revision history limit | `number` | No | `10` |
| `azure_notation_rolling_update_max_surge` | Azure notation rolling update max surge | `string` | No | `"25%"` |
| `azure_notation_rolling_update_max_unavailable` | Azure notation rolling update max unavailable | `string` | No | `"25%"` |
| `azure_notation_termination_grace_period_seconds` | Azure notation termination grace period in seconds | `number` | No | `5` |
| `azure_notation_security_context_run_as_non_root` | Azure notation security context run as non root | `bool` | No | `true` |
| `azure_notation_image` | Azure notation image | `string` | No | `"ghcr.io/nirmata/kyverno-notation-azure:latest"` |
| `azure_notation_image_pull_policy` | Azure notation image pull policy | `string` | No | `"Always"` |
| `azure_notation_memory_limit` | Azure notation memory limit | `string` | No | `"512Mi"` |
| `azure_notation_memory_request` | Azure notation memory request | `string` | No | `"32Mi"` |
| `azure_notation_cpu_request` | Azure notation CPU request | `string` | No | `"100m"` |
| `azure_notation_health_port` | Azure notation health port | `number` | No | `9443` |
| `azure_notation_liveness_probe_initial_delay_seconds` | Azure notation liveness probe initial delay in seconds | `number` | No | `30` |
| `azure_notation_liveness_probe_period_seconds` | Azure notation liveness probe period in seconds | `number` | No | `10` |
| `azure_notation_liveness_probe_timeout_seconds` | Azure notation liveness probe timeout in seconds | `number` | No | `5` |
| `azure_notation_liveness_probe_success_threshold` | Azure notation liveness probe success threshold | `number` | No | `1` |
| `azure_notation_liveness_probe_failure_threshold` | Azure notation liveness probe failure threshold | `number` | No | `3` |
| `azure_notation_readiness_probe_initial_delay_seconds` | Azure notation readiness probe initial delay in seconds | `number` | No | `10` |
| `azure_notation_readiness_probe_period_seconds` | Azure notation readiness probe period in seconds | `number` | No | `5` |
| `azure_notation_readiness_probe_timeout_seconds` | Azure notation readiness probe timeout in seconds | `number` | No | `3` |
| `azure_notation_readiness_probe_success_threshold` | Azure notation readiness probe success threshold | `number` | No | `1` |
| `azure_notation_readiness_probe_failure_threshold` | Azure notation readiness probe failure threshold | `number` | No | `3` |
| `azure_notation_security_context_run_as_user` | Azure notation security context run as user | `number` | No | `2000` |
| `azure_notation_security_context_run_as_group` | Azure notation security context run as group | `number` | No | `3000` |
| `azure_notation_security_context_allow_privilege_escalation` | Azure notation security context allow privilege escalation | `bool` | No | `false` |
| `azure_notation_security_context_read_only_root_filesystem` | Azure notation security context read only root filesystem | `bool` | No | `true` |
| `azure_notation_dir` | Azure notation directory | `string` | No | `"/notation"` |
| `azure_notation_service_name` | Azure notation service name | `string` | No | `"svc"` |
| `azure_notation_aws_region` | Azure notation AWS region | `string` | No | `"us-west-2"` |
| `azure_notation_default_trust_policy` | Azure notation default trust policy | `string` | No | `"aws-signer-trust-policy"` |
| `azure_notation_mount_path` | Azure notation mount path | `string` | No | `"/notation"` |
| `azure_notation_cache_max_size` | Azure notation cache max size | `number` | No | `2000` |
| `azure_notation_cache_ttl_duration_seconds` | Azure notation cache TTL duration in seconds | `number` | No | `7200` |
| `azure_notation_service_port` | Azure notation service port | `number` | No | `443` |
| `azure_notation_service_target_port` | Azure notation service target port | `number` | No | `9443` |
| `azure_notation_configmap_name` | Azure notation configmap name | `string` | No | `"notation-plugin-config"` |
| `azure_notation_configmap_debug` | Azure notation configmap debug | `string` | No | `"false"` |
| `trust_policy_name` | Trust policy name | `string` | No | `"tp-azure-alef"` |
| `azure_signer_trust_policy_name` | Azure signer trust policy name | `string` | No | `"azure-signer-tp"` |
| `trust_policy_registry_scopes` | Trust policy registry scopes | `list(string)` | No | `["*"]` |
| `trust_policy_signature_verification_level` | Trust policy signature verification level | `string` | No | `"strict"` |
| `azure_signer_trust_store_name` | Azure signer trust store name | `string` | No | `"azure-signer-ts"` |
| `trusted_identities` | Trusted identities | `list(string)` | No | `[]` |
| `trust_policy_version` | Trust policy version | `string` | No | `"1.0"` |
| `trust_store_name` | Trust store name | `string` | No | `"azure-signer-ts"` |
| `trust_store_ca_bundle` | Trust store CA bundle | `string` | No | `"-----BEGIN CERTIFICATE-----\n# Replace this with your Azure trusted certificate\n# This is a placeholder - you need to add your actual Azure signing certificate\nMIICWTCCAd6gAwIBAgIRAMq5Lmt4rqnUdi8qM4eIGbYwCgYIKoZIzj0EAwMwbDEL\nMAkGA1UEBhMCVVMxDDAKBgNVBAoMA0FXUzEVMBMGA1UECwwMQ3J5cHRvZ3JhcGh5\nMQswCQYDVQQIDAJXQTErMCkGA1UEAwwiQVdTIFNpZ25lciBDb2RlIFNpZ25pbmcg\nUm9vdCBDQSBHMTAgFw0yMjEwMjcyMTMzMjJaGA8yMTIyMTAyNzIyMzMyMlowbDEL\nMAkGA1UEBhMCVVMxDDAKBgNVBAoMA0FXUzEVMBMGA1UECwwMQ3J5cHRvZ3JhcGh5\nMQswCQYDVQQIDAJXQTErMCkGA1UEAwwiQVdTIFNpZ25lciBDb2RlIFNpZ25pbmcg\nUm9vdCBDQSBHMTB2MBAGByqGSM49AgEGBSuBBAAiA2IABM9+dM9WXbVyNOIP08oN\nIQW8DKKdBxP5nYNegFPLfGP0f7+0jweP8LUv1vlFZqVDep5ONus9IxwtIYBJLd36\n5Q3Z44Xnm4PY/wSI5xRvB/m+/B2PHc7Smh0P5s3Dt25oVKNCMEAwDwYDVR0TAQH/\nBAUwAwEB/zAdBgNVHQ4EFgQUONhd3abPX87l4YWKxjysv28QwAYwDgYDVR0PAQH/\nBAQDAgGGMAoGCCqGSM49BAMDA2kAMGYCMQCd32GnYU2qFCtKjZiveGfs+gCBlPi2\nHw0zU52LXIFC2GlcvwcekbiM6w0Azlr9qvMCMQDl4+Os0yd+fVlYMuovvxh8xpjQ\nNPJ9zRGyYa7+GNs64ty/Z6bzPHOKbGo4In3KKJo=\n-----END CERTIFICATE-----"` |
| `trust_store_type` | Trust store type | `string` | No | `"signingAuthority"` |
| `custom_azure_notation_sa_file` | Path to custom Azure Notation Service Account file (.yaml or .tpl) | `string` | No | `""` |
| `custom_azure_notation_file` | Path to custom Azure Notation main file (.yaml or .tpl) | `string` | No | `""` |
| `custom_trust_policy_file` | Path to custom Trust Policy file (.yaml or .tpl) | `string` | No | `""` |
| `custom_trust_store_file` | Path to custom Trust Store file (.yaml or .tpl) | `string` | No | `""` |
| `tags` | Tags for Kyverno resources | `map(string)` | No | `{}` |
| `azure_notation_sa_name` | ServiceAccount name for Azure Notation | `string` | No | `""` |
| `azure_notation_sa_namespace` | Namespace for the Azure Notation ServiceAccount | `string` | No | `""` |
| `azure_notation_sa_client_id` | Workload Identity Client ID annotated on the ServiceAccount | `string` | No | `""` |
| `azure_notation_sa_workload_identity_use` | Whether to use workload identity on the ServiceAccount | `string` | No | `""` |
| `trust_policy_namespace` | Namespace for the TrustPolicy resource | `string` | No | `""` |
| `trust_policy_trust_policies` | Trust policies map passed to the TrustPolicy template | `any` | No | `{}` |
| `trust_policy_signature_verification` | Signature verification settings for the TrustPolicy | `any` | No | `{}` |
| `trust_policy_trust_stores` | Trust stores configuration for the TrustPolicy | `any` | No | `{}` |
| `trust_policy_trusted_identities` | Trusted identities list for the TrustPolicy | `list(string)` | No | `[]` |
| `trust_store_namespace` | Namespace for the TrustStore resource | `string` | No | `""` |

## Outputs

| Name | Description |
|------|-------------|
| `kyverno_enabled` | Whether Kyverno is enabled |
| `kyverno_namespace` | Kyverno namespace |
| `kyverno_helm_release_name` | Kyverno Helm release name |
| `kyverno_helm_release_status` | Kyverno Helm release status |
| `kyverno_policies_enabled` | Whether Kyverno policies are enabled |
| `kyverno_policies_helm_release_name` | Kyverno Policies Helm release name |
| `kyverno_notation_azure_enabled` | Whether Azure Notation is enabled |
| `kyverno_version` | Kyverno chart version |

## Policy Types

The module includes several pre-configured policies:

### 1. Allowed Base Images Policy
- **Purpose**: Ensures only approved base images are used
- **Severity**: Medium
- **Mode**: Audit (configurable to Enforce)

### 2. Azure Notation Image Verification Policy
- **Purpose**: Verifies container images using Azure Notation service
- **Severity**: High
- **Mode**: Audit (configurable to Enforce)

### 3. Resource Limits Policy
- **Purpose**: Ensures all containers have resource limits defined
- **Severity**: Medium
- **Mode**: Audit (configurable to Enforce)

### 4. Security Context Policy
- **Purpose**: Ensures proper security context configuration
- **Severity**: High
- **Mode**: Audit (configurable to Enforce)

### 5. Image Pull Policy
- **Purpose**: Ensures image pull policy is defined
- **Severity**: Low
- **Mode**: Audit (configurable to Enforce)

## Azure Notation Integration

The module supports Azure Notation for image verification:

1. **Enable Azure Notation**:
```hcl
module "kyverno" {
  # ... other configuration ...
  
  enable_notation_azure = true
  azure_workload_identity_client_id = "your-client-id"
  acr_endpoint = "myregistry.azurecr.io"
}
```

2. **Configure Trust Policy**:
```hcl
module "kyverno" {
  # ... other configuration ...
  
  trust_policy_name = "azure-trust-policy"
  trust_policy_registry_scopes = ["myregistry.azurecr.io"]
  trust_policy_signature_verification_level = "strict"
}
```

## Security Features

- **RBAC Integration**: Proper role-based access control
- **Non-root Execution**: Runs as non-root user
- **Read-only Filesystem**: Prevents unauthorized modifications
- **Capability Dropping**: Removes unnecessary Linux capabilities
- **Seccomp Profile**: Uses RuntimeDefault seccomp profile
- **Workload Identity**: Secure Azure integration

## Monitoring

The module supports Prometheus monitoring:

```hcl
module "kyverno" {
  # ... other configuration ...

  metrics_enabled = true
  service_monitor_enabled = true
  prometheus_enabled = true
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| helm | ~> 3.0 |
| kubernetes | ~> 2.0 |
| azurerm | ~> 4.0 |
| kubectl | ~> 2.0 |

## Providers

| Name | Version |
|------|---------|
| azurerm | ~> 4.0 |
| helm | ~> 3.0 |
| kubernetes | ~> 2.0 |
| kubectl | ~> 2.0 |

## Examples

### Basic Installation

```hcl
module "kyverno" {
  source = "./modules/azure/aks-plugins/kyverno"

  install_kyverno = true
  cluster_name   = "my-aks-cluster"
  resource_group_name = "my-resource-group"
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

### With Azure Notation

```hcl
module "kyverno" {
  source = "./modules/azure/aks-plugins/kyverno"

  install_kyverno = true
  cluster_name   = "my-aks-cluster"
  resource_group_name = "my-resource-group"
  
  # Azure Notation
  enable_notation_azure = true
  azure_workload_identity_client_id = "your-client-id"
  acr_endpoint = "myregistry.azurecr.io"
  
  # Policies
  install_policies = true
  validationFailureAction = "Enforce"
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

### With Custom Policies

```hcl
module "kyverno" {
  source = "./modules/azure/aks-plugins/kyverno"

  install_kyverno = true
  cluster_name   = "my-aks-cluster"
  resource_group_name = "my-resource-group"
  
  # Custom configuration
  custom_values_file = "./kyverno-values.yaml"
  custom_policies_values_file = "./kyverno-policies-values.yaml"
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

## Troubleshooting

### Common Issues

1. **Policy Violations**: Check policy status and events
2. **Webhook Failures**: Verify webhook configuration and certificates
3. **Azure Notation Issues**: Check workload identity and ACR permissions

### Debugging

To debug Kyverno:

```bash
# Check Kyverno status
kubectl get pods -n kyverno

# Check policy status
kubectl get clusterpolicy

# Check policy violations
kubectl get policyviolation

# Check webhook status
kubectl get validatingwebhookconfiguration kyverno-resource-validating-webhook-cfg
```

## License

This module is part of the Azure AKS Terraform modules collection and follows the same licensing terms as the parent project.
