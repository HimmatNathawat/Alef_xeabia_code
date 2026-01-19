# Skooner Values for Azure AKS
# This template provides default values for Skooner deployment on Azure AKS

# Basic Configuration
replicaCount: ${replica_count}

# Image Configuration
image:
  repository: ${image_repository}
  tag: ${image_tag}
  pullPolicy: ${image_pull_policy}
  pullSecrets: ${image_pull_secrets}

# Service Configuration
service:
  type: ${service_type}
  port: ${service_port}
  targetPort: ${service_target_port}
  annotations: ${service_annotations}

# Ingress Configuration
ingress:
  enabled: ${ingress_enabled}
  className: ${ingress_class_name}
  annotations: ${ingress_annotations}
  hosts:
    - host: ${ingress_host}
      paths:
        - path: ${ingress_path}
          pathType: ${ingress_path_type}
  tls: ${ingress_tls}

# Resource Configuration
resources:
  limits:
    cpu: ${resources_limits_cpu}
    memory: ${resources_limits_memory}
  requests:
    cpu: ${resources_requests_cpu}
    memory: ${resources_requests_memory}

# Node Selector
nodeSelector: ${node_selector}

# Tolerations
tolerations: ${tolerations}

# Affinity
affinity: ${affinity}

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

# Pod Disruption Budget
podDisruptionBudget:
  enabled: ${pod_disruption_budget_enabled}
  minAvailable: ${pod_disruption_budget_min_available}
  maxUnavailable: ${pod_disruption_budget_max_unavailable}

# Network Policy
networkPolicy:
  enabled: ${network_policy_enabled}
  ingress: ${network_policy_ingress}
  egress: ${network_policy_egress}

# Monitoring
monitoring:
  enabled: ${monitoring_enabled}
  serviceMonitor:
    enabled: ${service_monitor_enabled}
    namespace: ${service_monitor_namespace}
    labels: ${service_monitor_labels}
    interval: ${service_monitor_interval}
    scrapeTimeout: ${service_monitor_scrape_timeout}

# Health Check
healthCheck:
  enabled: ${health_check_enabled}
  initialDelaySeconds: ${health_check_initial_delay_seconds}
  periodSeconds: ${health_check_period_seconds}
  timeoutSeconds: ${health_check_timeout_seconds}
  failureThreshold: ${health_check_failure_threshold}
  successThreshold: ${health_check_success_threshold}

# Liveness Probe
livenessProbe:
  enabled: ${liveness_probe_enabled}
  initialDelaySeconds: ${liveness_probe_initial_delay_seconds}
  periodSeconds: ${liveness_probe_period_seconds}
  timeoutSeconds: ${liveness_probe_timeout_seconds}
  failureThreshold: ${liveness_probe_failure_threshold}
  successThreshold: ${liveness_probe_success_threshold}

# Readiness Probe
readinessProbe:
  enabled: ${readiness_probe_enabled}
  initialDelaySeconds: ${readiness_probe_initial_delay_seconds}
  periodSeconds: ${readiness_probe_period_seconds}
  timeoutSeconds: ${readiness_probe_timeout_seconds}
  failureThreshold: ${readiness_probe_failure_threshold}
  successThreshold: ${readiness_probe_success_threshold}

# Pod Configuration
podAnnotations: ${pod_annotations}
podLabels: ${pod_labels}

# Deployment Configuration
deployment:
  strategy: ${deployment_strategy}
  revisionHistoryLimit: ${deployment_revision_history_limit}
  progressDeadlineSeconds: ${deployment_progress_deadline_seconds}

# Environment Variables
env:
  - name: NODE_ENV
    value: ${node_env}
  - name: LOG_LEVEL
    value: ${log_level}
  - name: DEBUG
    value: ${debug_enabled}

# Extra Environment Variables
extraEnv: ${extra_env}

# Extra Volumes
extraVolumes: ${extra_volumes}

# Extra Volume Mounts
extraVolumeMounts: ${extra_volume_mounts}

# Extra Arguments
extraArgs: ${extra_args}

# ConfigMap
configMap:
  enabled: ${configmap_enabled}
  data: ${configmap_data}

# Secret
secret:
  enabled: ${secret_enabled}
  data: ${secret_data}

# Persistent Volume
persistence:
  enabled: ${persistence_enabled}
  storageClass: ${persistence_storage_class}
  accessMode: ${persistence_access_mode}
  size: ${persistence_size}
  annotations: ${persistence_annotations}

# Helm Configuration
helm:
  releaseName: ${helm_release_name}
  chartVersion: ${skooner_version}
  repository: ${skooner_helm_repo_name}
  timeout: ${helm_timeout}
  wait: ${helm_wait}
  forceUpdate: ${helm_force_update}
  replace: ${helm_replace}

# Namespace Configuration
namespace:
  name: ${namespace}
  create: ${namespace_create}
  labels: ${namespace_labels}
  annotations: ${namespace_annotations}

# Azure Configuration
azure:
  enabled: ${azure_enabled}
  subscriptionId: ${azure_subscription_id}
  tenantId: ${azure_tenant_id}
  resourceGroup: ${azure_resource_group}
  clusterName: ${azure_cluster_name}
  location: ${azure_location}

# AKS Configuration
aks:
  enabled: ${aks_enabled}
  clusterName: ${aks_cluster_name}
  resourceGroup: ${aks_resource_group}
  location: ${aks_location}
  nodeResourceGroup: ${aks_node_resource_group}

# Skooner Specific Configuration
skooner:
  enabled: ${skooner_enabled}
  version: ${skooner_version}
  releaseName: ${skooner_release_name}
  namespace: ${namespace}
  
  # UI Configuration
  ui:
    enabled: ${skooner_ui_enabled}
    port: ${skooner_ui_port}
    path: ${skooner_ui_path}
    
  # API Configuration
  api:
    enabled: ${skooner_api_enabled}
    port: ${skooner_api_port}
    path: ${skooner_api_path}
    
  # Authentication Configuration
  auth:
    enabled: ${skooner_auth_enabled}
    type: ${skooner_auth_type}
    oidc:
      enabled: ${skooner_auth_oidc_enabled}
      issuer: ${skooner_auth_oidc_issuer}
      clientId: ${skooner_auth_oidc_client_id}
      clientSecret: ${skooner_auth_oidc_client_secret}
      scopes: ${skooner_auth_oidc_scopes}
      
  # RBAC Configuration
  rbac:
    enabled: ${skooner_rbac_enabled}
    clusterRole: ${skooner_rbac_cluster_role}
    role: ${skooner_rbac_role}
    
  # Metrics Configuration
  metrics:
    enabled: ${skooner_metrics_enabled}
    port: ${skooner_metrics_port}
    path: ${skooner_metrics_path}
    
  # Logging Configuration
  logging:
    enabled: ${skooner_logging_enabled}
    level: ${skooner_logging_level}
    format: ${skooner_logging_format}
    
  # Cache Configuration
  cache:
    enabled: ${skooner_cache_enabled}
    ttl: ${skooner_cache_ttl}
    maxSize: ${skooner_cache_max_size}
    
  # Security Configuration
  security:
    enabled: ${skooner_security_enabled}
    cors:
      enabled: ${skooner_security_cors_enabled}
      origins: ${skooner_security_cors_origins}
      methods: ${skooner_security_cors_methods}
      headers: ${skooner_security_cors_headers}
    csrf:
      enabled: ${skooner_security_csrf_enabled}
      secret: ${skooner_security_csrf_secret}
      
  # Performance Configuration
  performance:
    enabled: ${skooner_performance_enabled}
    workers: ${skooner_performance_workers}
    maxConnections: ${skooner_performance_max_connections}
    timeout: ${skooner_performance_timeout}
