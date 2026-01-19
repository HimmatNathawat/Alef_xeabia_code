locals {
  manifest_values_provided = var.skooner_values_file != "" && (
    endswith(var.skooner_values_file, ".yaml") || endswith(var.skooner_values_file, ".yml")
  )
  skooner_manifest = local.manifest_values_provided ? yamldecode(file(var.skooner_values_file)) : null
}

# Skooner Helm Release
resource "helm_release" "skooner" {
  count = var.enable_skooner ? 1 : 0

  name       = var.skooner_release_name
  repository = var.skooner_helm_repo_name
  chart      = "skooner"
  version    = var.skooner_version
  namespace  = var.namespace

  # Dynamic values configuration - prioritize YAML files, fallback to template files
  values = var.skooner_values_file != "" ? (
    endswith(var.skooner_values_file, ".yaml") || endswith(var.skooner_values_file, ".yml") ? [
      file(var.skooner_values_file)
      ] : [
      templatefile(var.skooner_values_file, {
        # Basic Configuration
        replica_count = var.replica_count

        # Image Configuration
        image_repository   = var.image_repository
        image_tag          = var.image_tag
        image_pull_policy  = var.image_pull_policy
        image_pull_secrets = var.image_pull_secrets

        # Service Configuration
        service_type        = var.service_type
        service_port        = var.service_port
        service_target_port = var.service_target_port
        service_annotations = var.service_annotations

        # Ingress Configuration
        ingress_enabled     = var.ingress_enabled
        ingress_class_name  = var.ingress_class_name
        ingress_annotations = var.ingress_annotations
        ingress_host        = var.ingress_host
        ingress_path        = var.ingress_path
        ingress_path_type   = var.ingress_path_type
        ingress_tls         = var.ingress_tls

        # Resource Configuration
        resources_limits_cpu      = var.resources_limits_cpu
        resources_limits_memory   = var.resources_limits_memory
        resources_requests_cpu    = var.resources_requests_cpu
        resources_requests_memory = var.resources_requests_memory

        # Scheduling Configuration
        node_selector = var.node_selector
        tolerations   = var.tolerations
        affinity      = var.affinity

        # Security Context Configuration
        security_context_run_as_non_root     = var.security_context_run_as_non_root
        security_context_run_as_user         = var.security_context_run_as_user
        security_context_run_as_group        = var.security_context_run_as_group
        security_context_fs_group            = var.security_context_fs_group
        pod_security_context_run_as_non_root = var.pod_security_context_run_as_non_root
        pod_security_context_run_as_user     = var.pod_security_context_run_as_user
        pod_security_context_run_as_group    = var.pod_security_context_run_as_group
        pod_security_context_fs_group        = var.pod_security_context_fs_group

        # Service Account Configuration
        service_account_create      = var.service_account_create
        service_account_name        = var.service_account_name
        service_account_annotations = var.service_account_annotations

        # RBAC Configuration
        rbac_create = var.rbac_create

        # Pod Disruption Budget Configuration
        pod_disruption_budget_enabled         = var.pod_disruption_budget_enabled
        pod_disruption_budget_min_available   = var.pod_disruption_budget_min_available
        pod_disruption_budget_max_unavailable = var.pod_disruption_budget_max_unavailable

        # Network Policy Configuration
        network_policy_enabled = var.network_policy_enabled
        network_policy_ingress = var.network_policy_ingress
        network_policy_egress  = var.network_policy_egress

        # Monitoring Configuration
        monitoring_enabled             = var.monitoring_enabled
        service_monitor_enabled        = var.service_monitor_enabled
        service_monitor_namespace      = var.service_monitor_namespace
        service_monitor_labels         = var.service_monitor_labels
        service_monitor_interval       = var.service_monitor_interval
        service_monitor_scrape_timeout = var.service_monitor_scrape_timeout

        # Health Check Configuration
        health_check_enabled               = var.health_check_enabled
        health_check_initial_delay_seconds = var.health_check_initial_delay_seconds
        health_check_period_seconds        = var.health_check_period_seconds
        health_check_timeout_seconds       = var.health_check_timeout_seconds
        health_check_failure_threshold     = var.health_check_failure_threshold
        health_check_success_threshold     = var.health_check_success_threshold

        # Liveness Probe Configuration
        liveness_probe_enabled               = var.liveness_probe_enabled
        liveness_probe_initial_delay_seconds = var.liveness_probe_initial_delay_seconds
        liveness_probe_period_seconds        = var.liveness_probe_period_seconds
        liveness_probe_timeout_seconds       = var.liveness_probe_timeout_seconds
        liveness_probe_failure_threshold     = var.liveness_probe_failure_threshold
        liveness_probe_success_threshold     = var.liveness_probe_success_threshold

        # Readiness Probe Configuration
        readiness_probe_enabled               = var.readiness_probe_enabled
        readiness_probe_initial_delay_seconds = var.readiness_probe_initial_delay_seconds
        readiness_probe_period_seconds        = var.readiness_probe_period_seconds
        readiness_probe_timeout_seconds       = var.readiness_probe_timeout_seconds
        readiness_probe_failure_threshold     = var.readiness_probe_failure_threshold
        readiness_probe_success_threshold     = var.readiness_probe_success_threshold

        # Pod Configuration
        pod_annotations = var.pod_annotations
        pod_labels      = var.pod_labels

        # Deployment Configuration
        deployment_strategy                  = var.deployment_strategy
        deployment_revision_history_limit    = var.deployment_revision_history_limit
        deployment_progress_deadline_seconds = var.deployment_progress_deadline_seconds

        # Environment Configuration
        node_env            = var.node_env
        log_level           = var.log_level
        debug_enabled       = var.debug_enabled
        extra_env           = var.extra_env
        extra_volumes       = var.extra_volumes
        extra_volume_mounts = var.extra_volume_mounts
        extra_args          = var.extra_args

        # ConfigMap and Secret Configuration
        configmap_enabled = var.configmap_enabled
        configmap_data    = var.configmap_data
        secret_enabled    = var.secret_enabled
        secret_data       = var.secret_data

        # Persistent Volume Configuration
        persistence_enabled       = var.persistence_enabled
        persistence_storage_class = var.persistence_storage_class
        persistence_access_mode   = var.persistence_access_mode
        persistence_size          = var.persistence_size
        persistence_annotations   = var.persistence_annotations

        # Helm Configuration
        helm_release_name      = var.skooner_release_name
        skooner_version        = var.skooner_version
        skooner_helm_repo_name = var.skooner_helm_repo_name
        helm_timeout           = var.helm_timeout
        helm_wait              = var.helm_wait
        helm_force_update      = var.helm_force_update
        helm_replace           = var.helm_replace

        # Namespace Configuration
        namespace             = var.namespace
        namespace_create      = var.namespace_create
        namespace_labels      = var.namespace_labels
        namespace_annotations = var.namespace_annotations

        # Azure Configuration
        azure_enabled         = var.azure_enabled
        azure_subscription_id = var.azure_subscription_id
        azure_tenant_id       = var.azure_tenant_id
        azure_resource_group  = var.azure_resource_group
        azure_cluster_name    = var.azure_cluster_name
        azure_location        = var.azure_location

        # AKS Configuration
        aks_enabled             = var.aks_enabled
        aks_cluster_name        = var.aks_cluster_name
        aks_resource_group      = var.aks_resource_group
        aks_location            = var.aks_location
        aks_node_resource_group = var.aks_node_resource_group

        # Skooner Specific Configuration
        skooner_enabled                     = var.enable_skooner
        skooner_ui_enabled                  = var.skooner_ui_enabled
        skooner_ui_port                     = var.skooner_ui_port
        skooner_ui_path                     = var.skooner_ui_path
        skooner_api_enabled                 = var.skooner_api_enabled
        skooner_api_port                    = var.skooner_api_port
        skooner_api_path                    = var.skooner_api_path
        skooner_auth_enabled                = var.skooner_auth_enabled
        skooner_auth_type                   = var.skooner_auth_type
        skooner_auth_oidc_enabled           = var.skooner_auth_oidc_enabled
        skooner_auth_oidc_issuer            = var.skooner_auth_oidc_issuer
        skooner_auth_oidc_client_id         = var.skooner_auth_oidc_client_id
        skooner_auth_oidc_client_secret     = var.skooner_auth_oidc_client_secret
        skooner_auth_oidc_scopes            = var.skooner_auth_oidc_scopes
        skooner_rbac_enabled                = var.skooner_rbac_enabled
        skooner_rbac_cluster_role           = var.skooner_rbac_cluster_role
        skooner_rbac_role                   = var.skooner_rbac_role
        skooner_metrics_enabled             = var.skooner_metrics_enabled
        skooner_metrics_port                = var.skooner_metrics_port
        skooner_metrics_path                = var.skooner_metrics_path
        skooner_logging_enabled             = var.skooner_logging_enabled
        skooner_logging_level               = var.skooner_logging_level
        skooner_logging_format              = var.skooner_logging_format
        skooner_cache_enabled               = var.skooner_cache_enabled
        skooner_cache_ttl                   = var.skooner_cache_ttl
        skooner_cache_max_size              = var.skooner_cache_max_size
        skooner_security_enabled            = var.skooner_security_enabled
        skooner_security_cors_enabled       = var.skooner_security_cors_enabled
        skooner_security_cors_origins       = var.skooner_security_cors_origins
        skooner_security_cors_methods       = var.skooner_security_cors_methods
        skooner_security_cors_headers       = var.skooner_security_cors_headers
        skooner_security_csrf_enabled       = var.skooner_security_csrf_enabled
        skooner_security_csrf_secret        = var.skooner_security_csrf_secret
        skooner_performance_enabled         = var.skooner_performance_enabled
        skooner_performance_workers         = var.skooner_performance_workers
        skooner_performance_max_connections = var.skooner_performance_max_connections
        skooner_performance_timeout         = var.skooner_performance_timeout
      })
    ]
    ) : [
    templatefile("${path.module}/skooner-values.tpl", {
      # Basic Configuration
      replica_count = var.replica_count

      # Image Configuration
      image_repository   = var.image_repository
      image_tag          = var.image_tag
      image_pull_policy  = var.image_pull_policy
      image_pull_secrets = var.image_pull_secrets

      # Service Configuration
      service_type        = var.service_type
      service_port        = var.service_port
      service_target_port = var.service_target_port
      service_annotations = var.service_annotations

      # Ingress Configuration
      ingress_enabled     = var.ingress_enabled
      ingress_class_name  = var.ingress_class_name
      ingress_annotations = var.ingress_annotations
      ingress_host        = var.ingress_host
      ingress_path        = var.ingress_path
      ingress_path_type   = var.ingress_path_type
      ingress_tls         = var.ingress_tls

      # Resource Configuration
      resources_limits_cpu      = var.resources_limits_cpu
      resources_limits_memory   = var.resources_limits_memory
      resources_requests_cpu    = var.resources_requests_cpu
      resources_requests_memory = var.resources_requests_memory

      # Scheduling Configuration
      node_selector = var.node_selector
      tolerations   = var.tolerations
      affinity      = var.affinity

      # Security Context Configuration
      security_context_run_as_non_root     = var.security_context_run_as_non_root
      security_context_run_as_user         = var.security_context_run_as_user
      security_context_run_as_group        = var.security_context_run_as_group
      security_context_fs_group            = var.security_context_fs_group
      pod_security_context_run_as_non_root = var.pod_security_context_run_as_non_root
      pod_security_context_run_as_user     = var.pod_security_context_run_as_user
      pod_security_context_run_as_group    = var.pod_security_context_run_as_group
      pod_security_context_fs_group        = var.pod_security_context_fs_group

      # Service Account Configuration
      service_account_create      = var.service_account_create
      service_account_name        = var.service_account_name
      service_account_annotations = var.service_account_annotations

      # RBAC Configuration
      rbac_create = var.rbac_create

      # Pod Disruption Budget Configuration
      pod_disruption_budget_enabled         = var.pod_disruption_budget_enabled
      pod_disruption_budget_min_available   = var.pod_disruption_budget_min_available
      pod_disruption_budget_max_unavailable = var.pod_disruption_budget_max_unavailable

      # Network Policy Configuration
      network_policy_enabled = var.network_policy_enabled
      network_policy_ingress = var.network_policy_ingress
      network_policy_egress  = var.network_policy_egress

      # Monitoring Configuration
      monitoring_enabled             = var.monitoring_enabled
      service_monitor_enabled        = var.service_monitor_enabled
      service_monitor_namespace      = var.service_monitor_namespace
      service_monitor_labels         = var.service_monitor_labels
      service_monitor_interval       = var.service_monitor_interval
      service_monitor_scrape_timeout = var.service_monitor_scrape_timeout

      # Health Check Configuration
      health_check_enabled               = var.health_check_enabled
      health_check_initial_delay_seconds = var.health_check_initial_delay_seconds
      health_check_period_seconds        = var.health_check_period_seconds
      health_check_timeout_seconds       = var.health_check_timeout_seconds
      health_check_failure_threshold     = var.health_check_failure_threshold
      health_check_success_threshold     = var.health_check_success_threshold

      # Liveness Probe Configuration
      liveness_probe_enabled               = var.liveness_probe_enabled
      liveness_probe_initial_delay_seconds = var.liveness_probe_initial_delay_seconds
      liveness_probe_period_seconds        = var.liveness_probe_period_seconds
      liveness_probe_timeout_seconds       = var.liveness_probe_timeout_seconds
      liveness_probe_failure_threshold     = var.liveness_probe_failure_threshold
      liveness_probe_success_threshold     = var.liveness_probe_success_threshold

      # Readiness Probe Configuration
      readiness_probe_enabled               = var.readiness_probe_enabled
      readiness_probe_initial_delay_seconds = var.readiness_probe_initial_delay_seconds
      readiness_probe_period_seconds        = var.readiness_probe_period_seconds
      readiness_probe_timeout_seconds       = var.readiness_probe_timeout_seconds
      readiness_probe_failure_threshold     = var.readiness_probe_failure_threshold
      readiness_probe_success_threshold     = var.readiness_probe_success_threshold

      # Pod Configuration
      pod_annotations = var.pod_annotations
      pod_labels      = var.pod_labels

      # Deployment Configuration
      deployment_strategy                  = var.deployment_strategy
      deployment_revision_history_limit    = var.deployment_revision_history_limit
      deployment_progress_deadline_seconds = var.deployment_progress_deadline_seconds

      # Environment Configuration
      node_env            = var.node_env
      log_level           = var.log_level
      debug_enabled       = var.debug_enabled
      extra_env           = var.extra_env
      extra_volumes       = var.extra_volumes
      extra_volume_mounts = var.extra_volume_mounts
      extra_args          = var.extra_args

      # ConfigMap and Secret Configuration
      configmap_enabled = var.configmap_enabled
      configmap_data    = var.configmap_data
      secret_enabled    = var.secret_enabled
      secret_data       = var.secret_data

      # Persistent Volume Configuration
      persistence_enabled       = var.persistence_enabled
      persistence_storage_class = var.persistence_storage_class
      persistence_access_mode   = var.persistence_access_mode
      persistence_size          = var.persistence_size
      persistence_annotations   = var.persistence_annotations

      # Helm Configuration
      helm_release_name      = var.skooner_release_name
      skooner_version        = var.skooner_version
      skooner_helm_repo_name = var.skooner_helm_repo_name
      helm_timeout           = var.helm_timeout
      helm_wait              = var.helm_wait
      helm_force_update      = var.helm_force_update
      helm_replace           = var.helm_replace

      # Namespace Configuration
      namespace             = var.namespace
      namespace_create      = var.namespace_create
      namespace_labels      = var.namespace_labels
      namespace_annotations = var.namespace_annotations

      # Azure Configuration
      azure_enabled         = var.azure_enabled
      azure_subscription_id = var.azure_subscription_id
      azure_tenant_id       = var.azure_tenant_id
      azure_resource_group  = var.azure_resource_group
      azure_cluster_name    = var.azure_cluster_name
      azure_location        = var.azure_location

      # AKS Configuration
      aks_enabled             = var.aks_enabled
      aks_cluster_name        = var.aks_cluster_name
      aks_resource_group      = var.aks_resource_group
      aks_location            = var.aks_location
      aks_node_resource_group = var.aks_node_resource_group

      # Skooner Specific Configuration
      skooner_enabled                     = var.enable_skooner
      skooner_ui_enabled                  = var.skooner_ui_enabled
      skooner_ui_port                     = var.skooner_ui_port
      skooner_ui_path                     = var.skooner_ui_path
      skooner_api_enabled                 = var.skooner_api_enabled
      skooner_api_port                    = var.skooner_api_port
      skooner_api_path                    = var.skooner_api_path
      skooner_auth_enabled                = var.skooner_auth_enabled
      skooner_auth_type                   = var.skooner_auth_type
      skooner_auth_oidc_enabled           = var.skooner_auth_oidc_enabled
      skooner_auth_oidc_issuer            = var.skooner_auth_oidc_issuer
      skooner_auth_oidc_client_id         = var.skooner_auth_oidc_client_id
      skooner_auth_oidc_client_secret     = var.skooner_auth_oidc_client_secret
      skooner_auth_oidc_scopes            = var.skooner_auth_oidc_scopes
      skooner_rbac_enabled                = var.skooner_rbac_enabled
      skooner_rbac_cluster_role           = var.skooner_rbac_cluster_role
      skooner_rbac_role                   = var.skooner_rbac_role
      skooner_metrics_enabled             = var.skooner_metrics_enabled
      skooner_metrics_port                = var.skooner_metrics_port
      skooner_metrics_path                = var.skooner_metrics_path
      skooner_logging_enabled             = var.skooner_logging_enabled
      skooner_logging_level               = var.skooner_logging_level
      skooner_logging_format              = var.skooner_logging_format
      skooner_cache_enabled               = var.skooner_cache_enabled
      skooner_cache_ttl                   = var.skooner_cache_ttl
      skooner_cache_max_size              = var.skooner_cache_max_size
      skooner_security_enabled            = var.skooner_security_enabled
      skooner_security_cors_enabled       = var.skooner_security_cors_enabled
      skooner_security_cors_origins       = var.skooner_security_cors_origins
      skooner_security_cors_methods       = var.skooner_security_cors_methods
      skooner_security_cors_headers       = var.skooner_security_cors_headers
      skooner_security_csrf_enabled       = var.skooner_security_csrf_enabled
      skooner_security_csrf_secret        = var.skooner_security_csrf_secret
      skooner_performance_enabled         = var.skooner_performance_enabled
      skooner_performance_workers         = var.skooner_performance_workers
      skooner_performance_max_connections = var.skooner_performance_max_connections
      skooner_performance_timeout         = var.skooner_performance_timeout
    })
  ]
  depends_on       = [var.aks_cluster_dependency]
  create_namespace = var.create_namespace
  wait             = var.wait
  timeout          = var.timeout
  replace          = var.replace
  force_update     = var.force_update
}


resource "kubernetes_ingress_v1" "skooner_extra" {
  count = var.enable_skooner && local.manifest_values_provided ? 1 : 0

  metadata {
    name        = local.skooner_manifest.metadata.name
    namespace   = local.skooner_manifest.metadata.namespace
    annotations = local.skooner_manifest.metadata.annotations
  }

  spec {
    dynamic "rule" {
      for_each = local.skooner_manifest.spec.rules
      content {
        host = rule.value.host
        http {
          dynamic "path" {
            for_each = rule.value.http.paths
            content {
              path      = path.value.path
              path_type = path.value.pathType
              backend {
                service {
                  name = path.value.backend.service.name
                  port {
                    number = path.value.backend.service.port.number
                  }
                }
              }
            }
          }
        }
      }
    }
  }

  depends_on = [helm_release.skooner]
}


# resource "kubernetes_manifest" "skooner_extra" {
#   count = var.enable_skooner && local.manifest_values_provided ? 1 : 0

#   manifest = yamldecode(file(var.skooner_values_file))

#   depends_on = [helm_release.skooner]
# }