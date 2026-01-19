# External DNS Configuration for Azure AKS
# This template provides default values for External DNS deployment

# Azure Configuration
provider: ${dns_provider}

# Domain Configuration
domainFilters: ${domain_filters}

# DNS Zone Configuration
txtOwnerId: ${txt_owner_id}
txtPrefix: _external-dns.

# Source Configuration
sources: ${sources}

# Policy Configuration
policy: ${policy}

# Logging Configuration
logLevel: ${log_level}
logFormat: ${log_format}

# Resource Configuration
resources:
  limits:
    cpu: ${cpu_limit}
    memory: ${memory_limit}
  requests:
    cpu: ${cpu_request}
    memory: ${memory_request}

# Replica Configuration
replicaCount: ${replica_count}

# Service Account Configuration
serviceAccount:
  create: ${service_account_create}
  name: ${service_account_name}
  annotations: ${yamlencode(service_account_annotations)}

# Security Context
securityContext:
  runAsNonRoot: ${security_context_run_as_non_root}
  runAsUser: ${security_context_run_as_user}
  fsGroup: ${security_context_fs_group}

# Pod Security Context
podSecurityContext:
  runAsNonRoot: ${pod_security_context_run_as_non_root}
  runAsUser: ${pod_security_context_run_as_user}
  fsGroup: ${pod_security_context_fs_group}

# Node Selector
nodeSelector: ${node_selector}

# Tolerations
tolerations: ${tolerations}

# Affinity
affinity: ${affinity}

# Pod Annotations
podAnnotations: ${yamlencode(pod_annotations)}

# Pod Labels
podLabels: ${yamlencode(pod_labels)}

# Service Configuration
service:
  type: ${service_type}
  port: ${service_port}

# RBAC Configuration
rbac:
  create: ${rbac_create}
  apiVersion: ${rbac_api_version}

# Service Monitor (for Prometheus)
serviceMonitor:
  enabled: ${service_monitor_enabled}
  labels: ${service_monitor_labels}
  interval: ${service_monitor_interval}
  scrapeTimeout: ${service_monitor_scrape_timeout}

# Additional Configuration
extraArgs: ${extra_args}

# Environment Variables
env: ${env_vars}

# Azure Config File Configuration (when using Azure provider)
# Mount azure-config ConfigMap for Azure authentication
%{ if provider == "azure" }
extraVolumes:
  - name: azure-config
    configMap:
      name: azure-config

extraVolumeMounts:
  - name: azure-config
    mountPath: /etc/kubernetes
    readOnly: true

extraEnv:
  - name: AZURE_CONFIG_FILE
    value: "/etc/kubernetes/azure.json"
%{ if !use_workload_identity }
  - name: AZURE_USE_MANAGED_IDENTITY_EXTENSION
    value: "${azure_use_managed_identity ? "true" : "false"}"
%{ endif }
%{ endif }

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

# Image Configuration
image:
  repository: ${image_repository}
  tag: ${image_tag}
  pullPolicy: ${image_pull_policy}
  pullSecrets: ${image_pull_secrets}

# Namespace Configuration
namespace:
  name: ${namespace}
  create: ${namespace_create}
  labels: ${namespace_labels}
  annotations: ${namespace_annotations}

# Helm Configuration
helm:
  releaseName: ${external_dns_release_name}
  chartVersion: ${external_dns_version}
  repository: ${external_dns_repository}
  timeout: ${helm_timeout}
  wait: ${wait_for_deployment}
  forceUpdate: ${force_update}
  recreatePods: ${recreate_pods}

# Azure DNS Configuration
azureDns:
  enabled: ${azure_dns_enabled}
  resourceGroup: ${azure_dns_resource_group}
  subscriptionId: ${azure_dns_subscription_id}
  tenantId: ${azure_dns_tenant_id}
  useManagedIdentity: ${azure_dns_use_managed_identity}
  managedIdentityClientId: ${azure_dns_managed_identity_client_id}

# DNS Provider Configuration
dnsProvider:
  name: ${dns_provider_name}
  config: ${dns_provider_config}

# Sync Configuration
sync:
  enabled: ${sync_enabled}
  interval: ${sync_interval}
  timeout: ${sync_timeout}

# Dry Run Configuration
dryRun: ${dry_run}

# Debug Configuration
debug: ${debug_enabled}

# Verbose Configuration
verbose: ${verbose_enabled}

# Registry Configuration
registry:
  txtPrefix: ${registry_txt_prefix}
  txtSuffix: ${registry_txt_suffix}
  ownerId: ${registry_owner_id}

# Annotation Configuration
annotationFilters: ${annotation_filters}

# Label Configuration
labelFilters: ${label_filters}

# Zone Configuration
zoneFilters: ${zone_filters}

# Exclude Configuration
excludeDomains: ${exclude_domains}

# Include Configuration
includeDomains: ${include_domains}

# FQDN Configuration
fqdnTemplate: ${fqdn_template}

# Combine FQDN Configuration
combineFQDNAnnotation: ${combine_fqdn_annotation}

# Ignore Hostname Annotation
ignoreHostnameAnnotation: ${ignore_hostname_annotation}

# Ignore Ingress TLS Secret
ignoreIngressTlsSecret: ${ignore_ingress_tls_secret}

# Compatibility Configuration
compatibility:
  kops: ${compatibility_kops}
  istio: ${compatibility_istio}
  knative: ${compatibility_knative}
  kong: ${compatibility_kong}
  traefik: ${compatibility_traefik}
