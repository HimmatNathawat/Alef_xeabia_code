# CloudZero Agent Configuration
# This template provides default values for CloudZero agent deployment

# Global Configuration
global:
  cloudProvider: azure
  clusterName: ${cluster_name}
  region: ${azure_region}
  cloudAccountId: ${azure_subscription_id}

# CloudZero Agent Configuration
agent:
  enabled: true
  image:
    repository: ${agent_image_repository}
    tag: ${agent_image_tag}
    pullPolicy: ${agent_image_pull_policy}
  
  # Resource Configuration
  resources:
    requests:
      cpu: ${agent_cpu_request}
      memory: ${agent_memory_request}
    limits:
      cpu: ${agent_cpu_limit}
      memory: ${agent_memory_limit}
  
  # Node Selection
  nodeSelector: ${agent_node_selector}
  tolerations: ${agent_tolerations}
  affinity: ${agent_affinity}
  
  # Environment Variables
  env:
    - name: CLOUDZERO_API_KEY
      valueFrom:
        secretKeyRef:
          name: ${cloudzero_secret_name}
          key: api-key
    - name: CLUSTER_NAME
      value: ${cluster_name}
    - name: CLOUD_ACCOUNT_ID
      value: ${azure_subscription_id}
    - name: REGION
      value: ${azure_region}
    - name: LOG_LEVEL
      value: ${log_level}

# Init Certificate Job Configuration
initCertJob:
  enabled: ${init_cert_job_enabled}
  image:
    repository: ${init_cert_image_repository}
    tag: ${init_cert_image_tag}
    pullPolicy: ${init_cert_image_pull_policy}
  
  resources:
    requests:
      cpu: ${init_cert_cpu_request}
      memory: ${init_cert_memory_request}
    limits:
      cpu: ${init_cert_cpu_limit}
      memory: ${init_cert_memory_limit}
  
  # Image Pull Secrets
  imagePullSecrets: ${init_cert_image_pull_secrets}

# Service Account Configuration
serviceAccount:
  create: ${service_account_create}
  name: ${service_account_name}
  annotations: ${service_account_annotations}

# RBAC Configuration
rbac:
  create: ${rbac_create}
  rules: ${rbac_rules}

# Pod Security Context
podSecurityContext:
  runAsNonRoot: ${pod_run_as_non_root}
  runAsUser: ${pod_run_as_user}
  runAsGroup: ${pod_run_as_group}
  fsGroup: ${pod_fs_group}

# Container Security Context
securityContext:
  allowPrivilegeEscalation: ${container_allow_privilege_escalation}
  readOnlyRootFilesystem: ${container_read_only_root_filesystem}
  runAsNonRoot: ${container_run_as_non_root}
  runAsUser: ${container_run_as_user}
  capabilities:
    drop:
      - ALL
    add: ${container_capabilities_add}

# Pod Disruption Budget
podDisruptionBudget:
  enabled: ${pdb_enabled}
  minAvailable: ${pdb_min_available}
  maxUnavailable: ${pdb_max_unavailable}

# Network Policy
networkPolicy:
  enabled: ${network_policy_enabled}
  ingress: ${network_policy_ingress}
  egress: ${network_policy_egress}

# Monitoring Configuration
monitoring:
  enabled: ${monitoring_enabled}
  serviceMonitor:
    enabled: ${service_monitor_enabled}
    labels: ${service_monitor_labels}
    interval: ${service_monitor_interval}
    scrapeTimeout: ${service_monitor_scrape_timeout}
  
  prometheusRule:
    enabled: ${prometheus_rule_enabled}
    labels: ${prometheus_rule_labels}
    rules: ${prometheus_rule_rules}

# Logging Configuration
logging:
  level: ${log_level}
  format: ${log_format}
  output: ${log_output}

# Health Check Configuration
healthCheck:
  enabled: ${health_check_enabled}
  initialDelaySeconds: ${health_check_initial_delay}
  periodSeconds: ${health_check_period}
  timeoutSeconds: ${health_check_timeout}
  failureThreshold: ${health_check_failure_threshold}
  successThreshold: ${health_check_success_threshold}

# Metrics Configuration
metrics:
  enabled: ${metrics_enabled}
  port: ${metrics_port}
  path: ${metrics_path}
  service:
    enabled: ${metrics_service_enabled}
    type: ${metrics_service_type}
    port: ${metrics_service_port}
    annotations: ${metrics_service_annotations}

# Secrets Configuration
secrets:
  cloudzeroApiKey:
    name: ${cloudzero_secret_name}
    key: api-key
    create: ${cloudzero_secret_create}
  
  dockerRegistry:
    name: ${docker_registry_secret_name}
    create: ${docker_registry_secret_create}

# Namespace Configuration
namespace:
  name: ${cloudzero_namespace}
  create: ${namespace_create}
  labels: ${namespace_labels}
  annotations: ${namespace_annotations}

# Helm Configuration
helm:
  releaseName: ${cloudzero_release_name}
  chartVersion: ${cloudzero_chart_version}
  repository: ${cloudzero_repository}
  timeout: ${helm_timeout}
  wait: ${wait_for_deployment}
  forceUpdate: ${force_update}
  recreatePods: ${recreate_pods}

# Azure Specific Configuration
azure:
  subscriptionId: ${azure_subscription_id}
  tenantId: ${azure_tenant_id}
  resourceGroup: ${azure_resource_group}
  region: ${azure_region}
  useManagedIdentity: ${azure_use_managed_identity}
  managedIdentityClientId: ${azure_managed_identity_client_id}

# Cost Optimization Configuration
costOptimization:
  enabled: ${cost_optimization_enabled}
  recommendations:
    enabled: ${cost_recommendations_enabled}
    frequency: ${cost_recommendations_frequency}
  alerts:
    enabled: ${cost_alerts_enabled}
    thresholds: ${cost_alerts_thresholds}

# Data Collection Configuration
dataCollection:
  enabled: ${data_collection_enabled}
  frequency: ${data_collection_frequency}
  retention: ${data_collection_retention}
  includeNamespaces: ${data_collection_include_namespaces}
  excludeNamespaces: ${data_collection_exclude_namespaces}
  includeLabels: ${data_collection_include_labels}
  excludeLabels: ${data_collection_exclude_labels}
