# CloudZero Agent Module for Azure AKS
# Deploys CloudZero agent for cost monitoring and optimization

# CloudZero Namespace
resource "kubernetes_namespace" "cloudzero" {
  count = var.install_cloudzero_agent ? 1 : 0

  metadata {
    name = var.cloudzero_namespace
    labels = {
      name = var.cloudzero_namespace
    }
  }
}

# Docker Registry Pull Secret
resource "kubernetes_secret" "docker_io_registrypullsecret" {
  count = var.install_cloudzero_agent && var.create_docker_registry_secret ? 1 : 0

  metadata {
    name      = var.docker_registry_secret_name
    namespace = kubernetes_namespace.cloudzero[0].metadata[0].name
  }
  type = "kubernetes.io/dockerconfigjson"
  data = {
    ".dockerconfigjson" = var.docker_registry_config_json
  }

  depends_on = [
    kubernetes_namespace.cloudzero
  ]
}

# CloudZero Agent Helm Release
resource "helm_release" "cloudzero_agent" {
  count = var.install_cloudzero_agent ? 1 : 0

  name       = var.cloudzero_release_name
  repository = var.cloudzero_repository
  chart      = "cloudzero-agent"
  version    = var.cloudzero_chart_version
  namespace  = kubernetes_namespace.cloudzero[0].metadata[0].name

  # CloudZero Configuration
  set = concat([
    {
      name  = "apiKey"
      value = var.cloudzero_api_key
    },
    {
      name  = "clusterName"
      value = var.cluster_name
    },
    {
      name  = "cloudAccountId"
      value = var.azure_subscription_id
    },
    {
      name  = "region"
      value = var.azure_region
    }
    ], var.create_docker_registry_secret ? [{
      name  = "initCertJob.imagePullSecrets[0].name"
      value = kubernetes_secret.docker_io_registrypullsecret[0].metadata[0].name
  }] : [])

  # Dynamic values configuration - use custom file if provided, otherwise use template
  values = var.cloudzero_values_file != "" ? [
    file(var.cloudzero_values_file)
    ] : [
    templatefile("${path.module}/cloudzero-values.tpl", {
      # Global Configuration
      cluster_name                     = var.cluster_name
      azure_region                     = var.azure_region
      azure_subscription_id            = var.azure_subscription_id
      azure_tenant_id                  = var.azure_tenant_id
      azure_resource_group             = var.azure_resource_group
      azure_use_managed_identity       = var.azure_use_managed_identity
      azure_managed_identity_client_id = var.azure_managed_identity_client_id

      # CloudZero Configuration
      cloudzero_namespace     = var.cloudzero_namespace
      cloudzero_release_name  = var.cloudzero_release_name
      cloudzero_chart_version = var.cloudzero_chart_version
      cloudzero_repository    = var.cloudzero_repository
      cloudzero_secret_name   = var.cloudzero_secret_name
      cloudzero_secret_create = var.cloudzero_secret_create

      # Agent Configuration
      agent_image_repository  = var.agent_image_repository
      agent_image_tag         = var.agent_image_tag
      agent_image_pull_policy = var.agent_image_pull_policy
      agent_cpu_request       = var.agent_cpu_request
      agent_memory_request    = var.agent_memory_request
      agent_cpu_limit         = var.agent_cpu_limit
      agent_memory_limit      = var.agent_memory_limit
      agent_node_selector     = var.agent_node_selector
      agent_tolerations       = var.agent_tolerations
      agent_affinity          = var.agent_affinity

      # Init Cert Job Configuration
      init_cert_job_enabled        = var.init_cert_job_enabled
      init_cert_image_repository   = var.init_cert_image_repository
      init_cert_image_tag          = var.init_cert_image_tag
      init_cert_image_pull_policy  = var.init_cert_image_pull_policy
      init_cert_cpu_request        = var.init_cert_cpu_request
      init_cert_memory_request     = var.init_cert_memory_request
      init_cert_cpu_limit          = var.init_cert_cpu_limit
      init_cert_memory_limit       = var.init_cert_memory_limit
      init_cert_image_pull_secrets = var.init_cert_image_pull_secrets

      # Service Account Configuration
      service_account_create      = var.service_account_create
      service_account_name        = var.service_account_name
      service_account_annotations = var.service_account_annotations

      # RBAC Configuration
      rbac_create = var.rbac_create
      rbac_rules  = var.rbac_rules

      # Security Configuration
      pod_run_as_non_root                  = var.pod_run_as_non_root
      pod_run_as_user                      = var.pod_run_as_user
      pod_run_as_group                     = var.pod_run_as_group
      pod_fs_group                         = var.pod_fs_group
      container_allow_privilege_escalation = var.container_allow_privilege_escalation
      container_read_only_root_filesystem  = var.container_read_only_root_filesystem
      container_run_as_non_root            = var.container_run_as_non_root
      container_run_as_user                = var.container_run_as_user
      container_capabilities_add           = var.container_capabilities_add

      # Pod Disruption Budget
      pdb_enabled         = var.pdb_enabled
      pdb_min_available   = var.pdb_min_available
      pdb_max_unavailable = var.pdb_max_unavailable

      # Network Policy
      network_policy_enabled = var.network_policy_enabled
      network_policy_ingress = var.network_policy_ingress
      network_policy_egress  = var.network_policy_egress

      # Monitoring Configuration
      monitoring_enabled             = var.monitoring_enabled
      service_monitor_enabled        = var.service_monitor_enabled
      service_monitor_labels         = var.service_monitor_labels
      service_monitor_interval       = var.service_monitor_interval
      service_monitor_scrape_timeout = var.service_monitor_scrape_timeout
      prometheus_rule_enabled        = var.prometheus_rule_enabled
      prometheus_rule_labels         = var.prometheus_rule_labels
      prometheus_rule_rules          = var.prometheus_rule_rules

      # Logging Configuration
      log_level  = var.log_level
      log_format = var.log_format
      log_output = var.log_output

      # Health Check Configuration
      health_check_enabled           = var.health_check_enabled
      health_check_initial_delay     = var.health_check_initial_delay
      health_check_period            = var.health_check_period
      health_check_timeout           = var.health_check_timeout
      health_check_failure_threshold = var.health_check_failure_threshold
      health_check_success_threshold = var.health_check_success_threshold

      # Metrics Configuration
      metrics_enabled             = var.metrics_enabled
      metrics_port                = var.metrics_port
      metrics_path                = var.metrics_path
      metrics_service_enabled     = var.metrics_service_enabled
      metrics_service_type        = var.metrics_service_type
      metrics_service_port        = var.metrics_service_port
      metrics_service_annotations = var.metrics_service_annotations

      # Secrets Configuration
      docker_registry_secret_name   = var.docker_registry_secret_name
      docker_registry_secret_create = var.docker_registry_secret_create

      # Namespace Configuration
      namespace_create      = var.namespace_create
      namespace_labels      = var.namespace_labels
      namespace_annotations = var.namespace_annotations

      # Helm Configuration
      helm_timeout        = var.helm_timeout
      wait_for_deployment = var.wait_for_deployment
      force_update        = var.force_update
      recreate_pods       = var.recreate_pods

      # Cost Optimization Configuration
      cost_optimization_enabled      = var.cost_optimization_enabled
      cost_recommendations_enabled   = var.cost_recommendations_enabled
      cost_recommendations_frequency = var.cost_recommendations_frequency
      cost_alerts_enabled            = var.cost_alerts_enabled
      cost_alerts_thresholds         = var.cost_alerts_thresholds

      # Data Collection Configuration
      data_collection_enabled            = var.data_collection_enabled
      data_collection_frequency          = var.data_collection_frequency
      data_collection_retention          = var.data_collection_retention
      data_collection_include_namespaces = var.data_collection_include_namespaces
      data_collection_exclude_namespaces = var.data_collection_exclude_namespaces
      data_collection_include_labels     = var.data_collection_include_labels
      data_collection_exclude_labels     = var.data_collection_exclude_labels
    })
  ]

  create_namespace = var.create_namespace
  wait             = var.wait_for_deployment
  timeout          = var.helm_timeout
  force_update     = var.force_update
  replace          = var.replace
  recreate_pods    = var.recreate_pods

  depends_on = [
    kubernetes_namespace.cloudzero,
    kubernetes_secret.docker_io_registrypullsecret
  ]
}
