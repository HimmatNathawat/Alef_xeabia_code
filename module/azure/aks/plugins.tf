# module "namespace" {
#   source                   = "../aks-namespaces"
#   create_custom_namespaces = var.create_custom_namespaces
#   managed_namespaces       = var.managed_namespaces
#   depends_on = [azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#   azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link]
# }

# module "cloudzero" {
#   source                  = "../aks-plugins/cloudzero"
#   install_cloudzero_agent = var.enable_cloudzero
#   # CloudZero Configuration
#   cloudzero_release_name  = "cloudzero-agent"
#   cloudzero_repository    = "https://cloudzero.github.io/cloudzero-charts"
#   cloudzero_chart_version = "1.2.5"
#   cloudzero_namespace     = "cloudzero"
#   create_namespace        = true
#   # CloudZero API Configuration
#   cloudzero_api_key     = var.cloudzero_api_key
#   cluster_name          = azurerm_kubernetes_cluster.main.name
#   azure_subscription_id = var.subscription_id
#   azure_region          = var.location
#   # Docker Registry Secret Configuration
#   create_docker_registry_secret = false
#   docker_registry_secret_name   = "dockerregistrypullsecret"
#   docker_registry_config_json   = ""
#   # Values File Configuration
#   cloudzero_values_file  = var.cloudzero_values_file
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main
#   # Deployment Configuration
#   wait_for_deployment = false
#   helm_timeout        = 300
#   force_update        = true
#   replace             = true
#   recreate_pods       = false
#   tags                = var.cloudzero_tags
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "datadog_plugin" {
#   source                 = "../aks-plugins/datadog"
#   install_datadog        = var.enable_datadog
#   chart_version          = "3.68.2"
#   datadog_values_file    = var.datadog_values_file
#   datadog_api_key        = var.datadog_api_key
#   datadog_app_key        = var.datadog_app_key
#   datadog_site           = "datadoghq.eu"
#   logs_enabled           = true
#   apm_enabled            = true
#   process_agent_enabled  = true
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "external_dns_plugin" {
#   source = "../aks-plugins/external-dns"

#   # Installation Control
#   install_external_dns = var.enable_external_dns

#   # AKS Configuration
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main

#   # External DNS Configuration
#   external_dns_release_name = "external-dns"
#   external_dns_repository   = "https://kubernetes-sigs.github.io/external-dns"
#   external_dns_version      = "1.14.5"
#   namespace                 = "kube-system"
#   create_namespace          = false

#   # Values File Configuration
#   external_dns_values_file = var.external_dns_values_file

#   # Deployment Configuration
#   wait_for_deployment = false
#   helm_timeout        = 300
#   force_update        = true
#   recreate_pods       = false

#   # Tags
#   tags = var.external_dns_tags
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "external_secrets_plugin" {
#   source                   = "../aks-plugins/external-secrets"
#   install_external_secrets = var.enable_external_secret
#   cluster_name             = azurerm_kubernetes_cluster.main.name
#   resource_group_name      = var.resource_group_name
#   aks_cluster_dependency   = azurerm_kubernetes_cluster.main
#   helm_release_name        = "external-secrets"
#   external_secrets_version = "0.20.2"
#   namespace                = "external-secrets"
#   create_namespace         = true
#   custom_values_file       = var.external_secrets_values_file
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
#   tags = var.external_secrets_tags
# }

# module "fluxcd_plugin" {
#   source = "../aks-plugins/fluxcd"

#   # AKS Configuration
#   cluster_name           = azurerm_kubernetes_cluster.main.name
#   resource_group_name    = var.resource_group_name
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main

#   # FluxCD Configuration
#   install_fluxcd      = var.enable_fluxcd
#   fluxcd_version      = "2.14.1"
#   fluxcd_sync_version = "1.10.0"
#   fluxcd_namespace    = "flux-system"

#   # GitHub Configuration
#   github_organization = "AlefEducation"
#   use_ssh_auth        = true
#   github_known_host   = var.github_known_host
#   # Repository Configuration - expanded set (RC repos commented out)
#   repositories = var.fluxcd_repositories
#   # FluxCD Sync Base Git Repository Configuration
#   flux_sync_base_gitrepo = var.flux_sync_base_gitrepo
#   # Namespace Mapping - expanded to match enabled repositories
#   namespace_repo_mapping = var.namespace_repo_mapping
#   # Team Namespaces - expanded to match enabled repositories
#   team_namespaces = var.fluxcd_team_namespaces

#   # Ensure namespaces are created by the FluxCD module
#   namespaces = var.fluxcd_namespace

#   # Kustomization Configuration (AWS Style - Simplified)
#   kustomization_config = var.kustomization_config

#   # Tags (use Kubernetes-compliant labels)
#   tags = var.fluxcd_tags
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "gremlin_plugin" {
#   source                  = "../aks-plugins/gremlin"
#   install_gremlin         = var.enable_gremlin
#   helm_release_name       = "gremlin"
#   helm_repository         = "https://helm.gremlin.com/"
#   chart_name              = "gremlin"
#   chart_version           = "0.9.0"
#   namespace               = "gremlin"
#   create_namespace        = false
#   gremlin_values_file     = var.gremlin_values_file
#   gremlin_team_secret     = var.gremlin_team_secret
#   gremlin_team_secret_key = "gremlin.secret.teamSecret"
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# # module "ingress_controller" {
# #   source                    = "../aks-plugins/ingress-controller"
# #   manifest_file             = var.ingress_controller_manifest_file
# #   enable_ingress_controller = var.enable_ingress_controller
# #   aks_cluster_dependency    = azurerm_kubernetes_cluster.main
# #   depends_on = [
# #     azurerm_kubernetes_cluster.main,
# #     azurerm_kubernetes_cluster_node_pool.user_pools,
# #     azurerm_role_assignment.aks_admin_group,
# #     azurerm_role_assignment.aks_user_group,
# #     azurerm_role_assignment.aks_identity_vm_contributor,
# #     azurerm_role_assignment.aks_identity_network_contributor,
# #     azurerm_role_assignment.aks_identity_acr_pull,
# #     azurerm_monitor_diagnostic_setting.aks_diagnostics,
# #     azurerm_monitor_data_collection_endpoint.prometheus_dce,
# #     azurerm_monitor_data_collection_rule.prometheus,
# #     azurerm_monitor_data_collection_rule_association.prometheus_aks,
# #     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
# #   ]
# # }

# module "kyverno_plugin" {
#   source = "..//aks-plugins/kyverno"

#   # Installation Control
#   install_kyverno       = var.enable_kyverno
#   install_policies      = var.enable_kyverno_policies
#   enable_notation_azure = var.enable_notation_azure

#   # AKS Configuration
#   cluster_name           = azurerm_kubernetes_cluster.main.name
#   resource_group_name    = var.location
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main

#   # Kyverno Configuration
#   namespace                      = "kyverno"
#   namespace_create               = false
#   kyverno_chart_version          = "3.1.4"
#   kyverno_policies_chart_version = "3.1.4"

#   # Custom Values Files
#   custom_values_file          = var.kyverno_values_file
#   custom_policies_values_file = var.kyverno_policies_values_file

#   # Policy Configuration
#   allowed_registries = var.kyverno_allowed_registries

#   validationFailureAction = "Audit"

#   namespaces_ignored = var.kyverno_namespace_ignored

#   # Azure Specific Configuration
#   acr_endpoint                      = var.kyverno_acr_endpoint
#   azure_workload_identity_client_id = var.kyverno_azure_workload_identity_client_id
#   azure_signer_id                   = var.kyverno_azure_signer_id

#   # Tags
#   tags = var.kyverno_tags
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "linkerd_plugin" {
#   source                             = "../aks-plugins/linkerd"
#   install_linkerd                    = var.enable_linkerd
#   linkerd_crd_helm_version           = "1.8.0"
#   linkerd_control_plane_helm_version = "1.9.0"
#   linkerd_values_file                = var.linkerd_values_file
#   aks_cluster_dependency             = azurerm_kubernetes_cluster.main
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "skooner_plugin" {
#   source = "../aks-plugins/skooner"

#   # Enable / Disable Skooner
#   enable_skooner = var.enable_skooner

#   # Helm Configuration
#   skooner_release_name   = "skooner"
#   skooner_helm_repo_name = "https://charts.christianhuth.de"
#   skooner_version        = "0.1.0"
#   skooner_values_file    = var.skooner_values_file

#   # Namespace for Skooner
#   namespace = "skooner"

#   # Helm Deployment Configuration
#   create_namespace       = true
#   wait                   = true
#   timeout                = 300
#   replace                = false
#   force_update           = false
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main
#   # Azure-style Tags
#   tags = var.skooner_tags
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "node_exporter_plugin" {
#   source = "../aks-plugins/node-exporter"

#   # Installation Control
#   install_node_exporter = var.enable_node_exporter

#   # AKS Configuration
#   cluster_name           = azurerm_kubernetes_cluster.main.name
#   resource_group_name    = var.resource_group_name
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main

#   # Node Exporter Configuration
#   helm_release_name     = "node-exporter"
#   node_exporter_version = "4.44.0"
#   namespace             = "monitoring"
#   create_namespace      = true

#   # ServiceMonitor Configuration (enable if using Prometheus Operator)
#   enable_service_monitor    = var.node_exporter_enable_service_monitor # Set to true if using kube-prometheus-stack
#   service_monitor_namespace = "monitoring"
#   service_monitor_interval  = "15s"

#   # Use custom values from local YAML file in plugins directory
#   custom_values_file = var.node_exporter_values_file

#   # Tags
#   tags = var.node_exporter_tags
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "karpenter_plugin" {
#   source = "../aks-plugins/karpenter"

#   # Enable Karpenter
#   enable_karpenter = var.enable_karpenter

#   # AKS Configuration
#   cluster_name                      = azurerm_kubernetes_cluster.main.name
#   resource_group_name               = var.resource_group_name
#   location                          = var.location
#   aks_cluster_id                    = azurerm_kubernetes_cluster.main.id
#   aks_cluster_identity_principal_id = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
#   aks_cluster_kube_config_raw       = azurerm_kubernetes_cluster.main.kube_config_raw
#   aks_cluster_endpoint              = azurerm_kubernetes_cluster.main.kube_config[0].host
#   aks_node_resource_group_name      = azurerm_kubernetes_cluster.main.node_resource_group

#   # Network Configuration - Using data sources since AKS module doesn't output these
#   vnet_id        = var.virtual_network_name
#   aks_subnet_id  = var.aks_subnet_name
#   vnet_subnet_id = var.aks_subnet_name

#   # NodePool Configuration
#   nodepool_configs = var.karpenter_nodepool_configs
#   # YAML File Configuration
#   nodeclass_file   = var.karpenter_nodeclass_file   # Custom AKSNodeClass file
#   create_nodeclass = var.karpenter_create_nodeclass # Enable AKSNodeClass creation

#   # AKS Cluster Dependency
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main

#   # Tags (Azure-compatible, no dots or special characters)
#   tags = var.karpenter_tags
#   depends_on = [azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "kube_state_metrics_plugin" {
#   source = "../aks-plugins/kube_state_metrics"

#   # Installation Control
#   enable_kube_state_metrics = var.enable_kube_state_metrics

#   # AKS Configuration
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main

#   # Kube State Metrics Configuration
#   kube_state_metrics_helm_release_name = var.kube_state_metrics_helm_release_name
#   kube_state_metrics_namespace_name    = var.kube_state_metrics_namespace_name
#   kube_state_metrics_chart_version     = var.kube_state_metrics_chart_version
#   kube_state_metrics_chart_repository  = var.kube_state_metrics_chart_repository
#   kube_state_metrics_chart_name        = var.kube_state_metrics_chart_name
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "sealed_secrets_plugin" {
#   source = "../aks-plugins/sealed_secrets"

#   # Installation Control
#   enable_sealed_secrets = var.enable_sealed_secrets

#   # AKS Configuration
#   aks_cluster_dependency = azurerm_kubernetes_cluster.main

#   # Sealed Secrets Configuration
#   sealed_secrets_helm_release_name = var.sealed_secrets_helm_release_name
#   sealed_secrets_namespace_name    = var.sealed_secrets_namespace_name
#   sealed_secrets_chart_version     = var.sealed_secrets_chart_version
#   sealed_secrets_chart_repository  = var.sealed_secrets_chart_repository
#   sealed_secrets_chart_name        = var.sealed_secrets_chart_name
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "ingress_controller_helm" {
#   source                       = "../aks-plugins/ingress-controller-helm"
#   enable_ingress_controller    = var.enable_ingress_controller
#   ingress_helm_release_name    = var.ingress_helm_release_name
#   ingress_helm_repository      = var.ingress_helm_repository
#   ingress_helm_chart           = var.ingress_helm_chart
#   ingress_helm_version         = var.ingress_helm_version
#   ingress_helm_values_file     = var.ingress_helm_values_file
#   ingress_service_account_name = var.ingress_service_account_name
#   ingress_grant_cluster_admin  = var.ingress_grant_cluster_admin
#   ingress_namespace            = var.ingress_namespace
#   aks_cluster_dependency       = azurerm_kubernetes_cluster.main
#   depends_on = [
#     azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#     azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link
#   ]
# }

# module "soda_plugin" {
#   source                          = "../aks-plugins/soda"
#   enable_soda                     = var.enable_soda
#   soda_helm_release_name          = var.soda_helm_release_name
#   soda_helm_repository            = var.soda_helm_repository
#   soda_namespace                  = var.soda_namespace
#   soda_chart_name                 = var.soda_chart_name
#   soda_values_file                = var.soda_values_file
#   soda_api_key_id_secret_name     = var.soda_api_key_id_secret_name
#   soda_api_key_secret_secret_name = var.soda_api_key_secret_secret_name
#   aks_cluster_dependency          = azurerm_kubernetes_cluster.main
#   depends_on = [azurerm_kubernetes_cluster.main,
#     azurerm_kubernetes_cluster_node_pool.user_pools,
#     azurerm_role_assignment.aks_admin_group,
#     azurerm_role_assignment.aks_user_group,
#     azurerm_role_assignment.aks_identity_vm_contributor,
#     azurerm_role_assignment.aks_identity_network_contributor,
#     azurerm_role_assignment.aks_identity_acr_pull,
#     azurerm_monitor_diagnostic_setting.aks_diagnostics,
#     azurerm_monitor_data_collection_endpoint.prometheus_dce,
#     azurerm_monitor_data_collection_rule.prometheus,
#     azurerm_monitor_data_collection_rule_association.prometheus_aks,
#   azurerm_private_dns_zone_virtual_network_link.aks_api_vnet_link]
# }