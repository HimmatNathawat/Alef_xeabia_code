# Kyverno Values for Azure AKS
# This template provides default values for Kyverno deployment on Azure AKS

admissionController:
  replicas: ${admission_controller_replicas}
  readinessProbe:
    periodSeconds: ${admission_controller_readiness_probe_period_seconds}
    timeoutSeconds: ${admission_controller_readiness_probe_timeout_seconds}
  container:
    resources:
      limits:
        memory: ${admission_controller_memory_limit}
        cpu: ${admission_controller_cpu_limit}
      requests:
        memory: ${admission_controller_memory_request}
        cpu: ${admission_controller_cpu_request}
    extraArgs:
      clientRateLimitBurst: "${admission_controller_client_rate_limit_burst}"
      clientRateLimitQPS: "${admission_controller_client_rate_limit_qps}"

backgroundController:
  replicas: ${background_controller_replicas}
  resources:
    limits:
      memory: ${background_controller_memory_limit}
      cpu: ${background_controller_cpu_limit}
    requests:
      memory: ${background_controller_memory_request}
      cpu: ${background_controller_cpu_request}

cleanupController:
  replicas: ${cleanup_controller_replicas}
  resources:
    limits:
      memory: ${cleanup_controller_memory_limit}
      cpu: ${cleanup_controller_cpu_limit}
    requests:
      memory: ${cleanup_controller_memory_request}
      cpu: ${cleanup_controller_cpu_request}

reportsController:
  replicas: ${reports_controller_replicas}
  resources:
    limits:
      memory: ${reports_controller_memory_limit}
      cpu: ${reports_controller_cpu_limit}
    requests:
      memory: ${reports_controller_memory_request}
      cpu: ${reports_controller_cpu_request}

# Security Context
securityContext:
  runAsNonRoot: ${security_context_run_as_non_root}
  runAsUser: ${security_context_run_as_user}
  runAsGroup: ${security_context_run_as_group}
  fsGroup: ${security_context_fs_group}

# Pod Security Context
podSecurityContext:
  runAsNonRoot: ${pod_security_context_run_as_non_root}
  runAsUser: ${pod_security_context_run_as_user}
  runAsGroup: ${pod_security_context_run_as_group}
  fsGroup: ${pod_security_context_fs_group}

# Service Account
serviceAccount:
  create: ${service_account_create}
  name: ${service_account_name}
  annotations: ${service_account_annotations}

# RBAC
rbac:
  create: ${rbac_create}

# Network Policy
networkPolicy:
  enabled: ${network_policy_enabled}

# Pod Disruption Budget
podDisruptionBudget:
  enabled: ${pod_disruption_budget_enabled}
  minAvailable: ${pod_disruption_budget_min_available}

# Metrics
metrics:
  enabled: ${metrics_enabled}
  serviceMonitor:
    enabled: ${metrics_service_monitor_enabled}
    namespace: ${metrics_service_monitor_namespace}
    labels: ${metrics_service_monitor_labels}

# Webhook Configuration
webhook:
  timeoutSeconds: ${webhook_timeout_seconds}
  failurePolicy: ${webhook_failure_policy}

# Resource Validation
resourceValidation:
  enabled: ${resource_validation_enabled}

# Background Scan
backgroundScan:
  enabled: ${background_scan_enabled}
  interval: ${background_scan_interval}

# Image Verification
imageVerification:
  enabled: ${image_verification_enabled}

# Policy Exceptions
policyExceptions:
  enabled: ${policy_exceptions_enabled}

# Generate Policy
generatePolicy:
  enabled: ${generate_policy_enabled}

# Mutate Policy
mutatePolicy:
  enabled: ${mutate_policy_enabled}

# Validate Policy
validatePolicy:
  enabled: ${validate_policy_enabled}

# Verify Images Policy
verifyImagesPolicy:
  enabled: ${verify_images_policy_enabled}

# Namespace Labels
namespaceLabels: ${namespace_labels}

# Pod Labels
podLabels: ${pod_labels}

# Pod Annotations
podAnnotations: ${pod_annotations}

# Node Selector
nodeSelector: ${node_selector}

# Tolerations
tolerations: ${tolerations}

# Affinity
affinity: ${affinity}

# Priority Class
priorityClassName: ${priority_class_name}

# Image Configuration
image:
  repository: ${image_repository}
  tag: ${image_tag}
  pullPolicy: ${image_pull_policy}
  pullSecrets: ${image_pull_secrets}

# Extra Volumes
extraVolumes: ${extra_volumes}

# Extra Volume Mounts
extraVolumeMounts: ${extra_volume_mounts}

# Extra Environment Variables
extraEnv: ${extra_env}

# Extra Arguments
extraArgs: ${extra_args}

# Logging
logLevel: ${log_level}

# Debug
debug: ${debug_enabled}

# Verbose
verbose: ${verbose_enabled}

# Config
config:
  resourceFilters: ${resource_filters}
  excludeGroupRole: ${exclude_group_role}
  excludeUsername: ${exclude_username}
  excludeResourceName: ${exclude_resource_name}
  excludeResourceNamespace: ${exclude_resource_namespace}

# Helm Configuration
helm:
  releaseName: ${helm_release_name}
  chartVersion: ${kyverno_chart_version}
  repository: ${kyverno_repository}
  timeout: ${helm_timeout}
  wait: ${helm_wait}
  forceUpdate: ${helm_force_update}
  recreatePods: ${helm_recreate_pods}

# Namespace Configuration
namespace:
  name: ${namespace}
  create: ${namespace_create}
  labels: ${namespace_labels}
  annotations: ${namespace_annotations}

# Azure Configuration
azure:
  enabled: ${azure_enabled}
  workloadIdentity:
    enabled: ${azure_workload_identity_enabled}
    clientId: ${azure_workload_identity_client_id}
    tenantId: ${azure_workload_identity_tenant_id}
    subscriptionId: ${azure_workload_identity_subscription_id}

# ACR Configuration
acr:
  enabled: ${acr_enabled}
  endpoint: ${acr_endpoint}
  username: ${acr_username}
  password: ${acr_password}

# Notation Configuration
notation:
  enabled: ${notation_enabled}
  azure:
    enabled: ${notation_azure_enabled}
    signerId: ${azure_signer_id}
    trustPolicy: ${notation_trust_policy}
    trustStore: ${notation_trust_store}

# Policy Configuration
policies:
  enabled: ${policies_enabled}
  validationFailureAction: ${validation_failure_action}
  webhookTimeoutSeconds: ${policies_webhook_timeout_seconds}
  customPolicies: ${custom_policies}

# Monitoring Configuration
monitoring:
  enabled: ${monitoring_enabled}
  prometheus:
    enabled: ${prometheus_enabled}
    serviceMonitor:
      enabled: ${prometheus_service_monitor_enabled}
      namespace: ${prometheus_service_monitor_namespace}
      labels: ${prometheus_service_monitor_labels}
      interval: ${prometheus_service_monitor_interval}
      scrapeTimeout: ${prometheus_service_monitor_scrape_timeout}

# Health Check Configuration
healthCheck:
  enabled: ${health_check_enabled}
  initialDelaySeconds: ${health_check_initial_delay_seconds}
  periodSeconds: ${health_check_period_seconds}
  timeoutSeconds: ${health_check_timeout_seconds}
  failureThreshold: ${health_check_failure_threshold}
  successThreshold: ${health_check_success_threshold}

# Liveness Probe Configuration
livenessProbe:
  enabled: ${liveness_probe_enabled}
  initialDelaySeconds: ${liveness_probe_initial_delay_seconds}
  periodSeconds: ${liveness_probe_period_seconds}
  timeoutSeconds: ${liveness_probe_timeout_seconds}
  failureThreshold: ${liveness_probe_failure_threshold}
  successThreshold: ${liveness_probe_success_threshold}

# Readiness Probe Configuration
readinessProbe:
  enabled: ${readiness_probe_enabled}
  initialDelaySeconds: ${readiness_probe_initial_delay_seconds}
  periodSeconds: ${readiness_probe_period_seconds}
  timeoutSeconds: ${readiness_probe_timeout_seconds}
  failureThreshold: ${readiness_probe_failure_threshold}
  successThreshold: ${readiness_probe_success_threshold}
