# # Outputs for AKS Configuration

# # Cluster Information
# output "cluster_id" {
#   description = "The ID of the AKS cluster"
#   value       = module.aks_cluster.cluster_id
# }

# output "cluster_name" {
#   description = "The name of the AKS cluster"
#   value       = module.aks_cluster.cluster_name
# }

# output "cluster_fqdn" {
#   description = "The FQDN of the AKS cluster"
#   value       = module.aks_cluster.cluster_fqdn
# }

# output "cluster_private_fqdn" {
#   description = "The private FQDN of the AKS cluster"
#   value       = module.aks_cluster.cluster_private_fqdn
# }

# # Kubernetes Configuration
# output "kube_config_host" {
#   description = "Kubernetes cluster host"
#   value       = module.aks_cluster.kube_config_host
#   sensitive   = true
# }

# output "kube_config_client_certificate" {
#   description = "Kubernetes client certificate"
#   value       = module.aks_cluster.kube_config_client_certificate
#   sensitive   = true
# }

# output "kube_config_client_key" {
#   description = "Kubernetes client key"
#   value       = module.aks_cluster.kube_config_client_key
#   sensitive   = true
# }

# output "kube_config_cluster_ca_certificate" {
#   description = "Kubernetes cluster CA certificate"
#   value       = module.aks_cluster.kube_config_cluster_ca_certificate
#   sensitive   = true
# }

# # Identity Information
# output "kubelet_identity" {
#   description = "Kubelet identity"
#   value       = module.aks_cluster.kubelet_identity
# }

# output "user_assigned_identity_id" {
#   description = "User assigned identity ID"
#   value       = module.aks_cluster.user_assigned_identity_id
# }

# output "user_assigned_identity_principal_id" {
#   description = "User assigned identity principal ID"
#   value       = module.aks_cluster.user_assigned_identity_principal_id
# }

# # Network Information
# output "node_resource_group" {
#   description = "The name of the resource group containing the node pools"
#   value       = module.aks_cluster.node_resource_group
# }

# output "network_profile" {
#   description = "Network profile of the AKS cluster"
#   value       = module.aks_cluster.network_profile
# }

# # Node Pools Information
# output "default_node_pool" {
#   description = "Default node pool information"
#   value       = module.aks_cluster.default_node_pool
# }

# output "user_node_pools" {
#   description = "User node pools information"
#   value       = module.aks_cluster.user_node_pools
# }

# # OIDC Information
# output "oidc_issuer_url" {
#   description = "OIDC issuer URL"
#   value       = module.aks_cluster.oidc_issuer_url
# }

# # Add-ons Information (deprecated - use individual addon outputs)
# # output "addon_profile" {
# #   description = "Add-on profile of the AKS cluster"
# #   value       = module.aks_cluster.addon_profile
# # }

# # RBAC Information (deprecated - use individual RBAC outputs)
# # output "role_based_access_control" {
# #   description = "RBAC configuration"
# #   value       = module.aks_cluster.role_based_access_control
# # }

# # Maintenance Information
# output "maintenance_window" {
#   description = "Maintenance window configuration"
#   value       = module.aks_cluster.maintenance_window
# }

# # Security Information (deprecated - use individual security outputs)
# # output "security_profile" {
# #   description = "Security profile of the AKS cluster"
# #   value       = module.aks_cluster.security_profile
# # }

# # Workload Identity Information (deprecated - use individual workload identity outputs)
# # output "workload_identity" {
# #   description = "Workload identity configuration"
# #   value       = module.aks_cluster.workload_identity
# # }

# # Key Vault Secrets Provider Information
# output "key_vault_secrets_provider" {
#   description = "Key Vault secrets provider configuration"
#   value       = module.aks_cluster.key_vault_secrets_provider
# }

# # Monitoring Information
# output "monitor_metrics" {
#   description = "Monitor metrics configuration"
#   value       = module.aks_cluster.monitor_metrics
# }

# # Resource Group Information
# output "resource_group_name" {
#   description = "Resource group name"
#   value       = module.aks_cluster.resource_group_name
# }

# output "location" {
#   description = "Location of the AKS cluster"
#   value       = module.aks_cluster.location
# }

# # Subscription Information
# output "subscription_id" {
#   description = "Azure subscription ID"
#   value       = data.azurerm_client_config.current.subscription_id
# }

# # Namespaces Information
# # COMMENTED OUT - Will be enabled after basic AKS cluster is working
# # output "team_namespaces" {
# #   description = "Created team namespaces"
# #   value       = module.aks_cluster.team_namespaces
# # }

# # Container Registry Information
# output "container_registry_id" {
#   description = "Container registry ID"
#   value       = data.azurerm_container_registry.acr.id
# }

# output "acr_integration_enabled" {
#   description = "Whether ACR integration is enabled via role assignment"
#   value       = module.aks_cluster.acr_integration_enabled
# }

# # Registry Secrets
# # COMMENTED OUT - null_resource blocks disabled
# # output "registry_secrets_created" {
# #   description = "Whether registry secrets were created"
# #   value       = module.aks_cluster.registry_secrets_created
# # }

# # Azure AD Groups Information
# # output "aks_admin_group_id" {
# #   description = "Object ID of AKS Admin group"
# #   value       = "a9924e46-d48a-4d34-9b03-945c0ca435b"
# # }

# # output "aks_admin_group_name" {
# #   description = "Display name of AKS Admin group"
# #   value       = "alef-nprd-kubernetes"
# # }

# # output "azuread_groups" {
# #   description = "Azure AD group information"
# #   value = {
# #     "alef_nprd_kubernetes" = {
# #       id          = "a9924e46-d48a-4d34-9b03-945c0ca435b"
# #       display_name = "alef-nprd-kubernetes"
# #       description = "AKS Admin Group"
# #     }
# #   }
# # }

# # output "container_registry_login_server" {
# #   description = "Container registry login server"
# #   value       = data.azurerm_container_registry.nprd_acr.login_server
# # }

# # # Log Analytics Information
# # output "log_analytics_workspace_id" {
# #   description = "Log Analytics workspace ID"
# #   value       = data.azurerm_log_analytics_workspace.nprd_law.id
# # }

# # # Tags
# # output "tags" {
# #   description = "Tags applied to the AKS cluster"
# #   value       = module.aks_cluster.tags
# # }

# # // Ingress Controller Helm Outputs
# # output "ingress_controller_deployed" {
# #   description = "Whether the ingress controller has been deployed"
# #   value       = module.ingress_controller.ingress_applied
# # }

# # # Team Namespaces Outputs
# # output "team_namespaces" {
# #   description = "Created team namespaces"
# #   value = {
# #     "e2e" = {
# #       name        = "e2e"
# #       labels = {
# #         "team" = "e2e"
# #         "environment" = "non-prod"
# #         "managed-by" = "terraform"
# #         "created-by" = "aks-module"
# #         "project" = "AlefEducation"
# #         "department" = "engineering"
# #         "cost-center" = "it-infrastructure"
# #         "owner" = "devops-team"
# #         "backup" = "enabled"
# #         "monitoring" = "enabled"
# #         "tier" = "application"
# #       }
# #       annotations = {
# #         "description" = "Namespace for e2e team"
# #         "created-at" = "dynamic"
# #         "contact" = "devops@alefeducation.com"
# #         "compliance" = "pci-dss"
# #         "documentation" = "https://docs.alefeducation.com/kubernetes"
# #         "support-channel" = "#devops-support"
# #         "data-classification" = "internal"
# #         "backup-schedule" = "daily"
# #       }
# #     }
# #   }
# # }

# # output "team_namespaces_count" {
# #   description = "Number of team namespaces created"
# #   value       = 1  # Only e2e namespace is created
# # }

# # # FluxCD Plugin Outputs - COMMENTED OUT (Module not currently declared)
# # # output "fluxcd_installed" {
# # #   description = "Whether FluxCD has been installed"
# # #   value       = module.fluxcd_plugin.fluxcd_installed
# # # }

# # # output "fluxcd_namespace" {
# # #   description = "FluxCD system namespace"
# # #   value       = module.fluxcd_plugin.fluxcd_namespace
# # # }

# # # output "fluxcd_version" {
# # #   description = "Installed FluxCD version"
# # #   value       = module.fluxcd_plugin.fluxcd_version
# # # }

# # # output "git_repositories" {
# # #   description = "Created GitRepository resources"
# # #   value       = module.fluxcd_plugin.git_repositories
# # # }

# # # output "git_repositories_count" {
# # #   description = "Number of GitRepository resources created"
# # #   value       = module.fluxcd_plugin.git_repositories_count
# # # }

# # # output "kustomizations" {
# # #   description = "Created Kustomization resources"
# # #   value       = module.fluxcd_plugin.kustomizations
# # # }

# # # output "kustomizations_count" {
# # #   description = "Number of Kustomization resources created"
# # #   value       = module.fluxcd_plugin.kustomizations_count
# # # }

# # # output "namespace_repo_mapping" {
# # #   description = "Mapping of namespaces to their repositories"
# # #   value       = module.fluxcd_plugin.namespace_repo_mapping
# # # }

# # # output "monitoring_enabled" {
# # #   description = "Whether monitoring is enabled for FluxCD"
# # #   value       = module.fluxcd_plugin.monitoring_enabled
# # # }

# # # output "security_enabled" {
# # #   description = "Whether security features are enabled for FluxCD"
# # #   value       = module.fluxcd_plugin.security_enabled
# # # }

# # # output "fluxcd_status" {
# # #   description = "FluxCD module status information"
# # #   value       = module.fluxcd_plugin.status
# # # }

# # # Node Exporter Plugin Outputs
# # ## Node Exporter Plugin Outputs - COMMENTED OUT (Module not declared)
# # # output "node_exporter_installed" {
# # #   description = "Whether Node Exporter has been installed"
# # #   value       = module.node_exporter_plugin.node_exporter_installed
# # # }
# # #
# # # output "node_exporter_namespace" {
# # #   description = "Kubernetes namespace where Node Exporter is deployed"
# # #   value       = module.node_exporter_plugin.node_exporter_namespace
# # # }
# # #
# # # output "node_exporter_version" {
# # #   description = "Installed Node Exporter version"
# # #   value       = module.node_exporter_plugin.node_exporter_version
# # # }
# # #
# # # output "node_exporter_helm_release_name" {
# # #   description = "Name of the Node Exporter Helm release"
# # #   value       = module.node_exporter_plugin.helm_release_name
# # # }
# # #
# # # output "node_exporter_service_monitor_enabled" {
# # #   description = "Whether ServiceMonitor is enabled for Node Exporter"
# # #   value       = module.node_exporter_plugin.service_monitor_enabled
# # # }
# # #
# # # output "node_exporter_host_network_enabled" {
# # #   description = "Whether host network is enabled for Node Exporter"
# # #   value       = module.node_exporter_plugin.host_network_enabled
# # # }
# # #
# # # output "node_exporter_rbac_enabled" {
# # #   description = "Whether RBAC is enabled for Node Exporter"
# # #   value       = module.node_exporter_plugin.rbac_enabled
# # # }

# # # External DNS Plugin Outputs
# # output "external_dns_enabled" {
# #   description = "Whether External DNS is enabled"
# #   value       = module.external_dns_plugin.external_dns_enabled
# # }

# # output "external_dns_namespace" {
# #   description = "Namespace where External DNS is deployed"
# #   value       = module.external_dns_plugin.external_dns_namespace
# # }

# # output "external_dns_release_name" {
# #   description = "Name of the External DNS Helm release"
# #   value       = module.external_dns_plugin.external_dns_release_name
# # }

# # output "external_dns_status" {
# #   description = "Status of the External DNS Helm release"
# #   value       = module.external_dns_plugin.external_dns_status
# # }

# # output "external_dns_version" {
# #   description = "Version of External DNS installed"
# #   value       = module.external_dns_plugin.external_dns_version
# # }


# # # CNI Metrics Helper Plugin Outputs
# # # output "cni_metrics_helper_enabled" {
# # #   description = "Whether CNI Metrics Helper is enabled"
# # #   value       = module.cni_metrics_helper_plugin.cni_metrics_helper_enabled
# # # }

# # # output "cni_metrics_helper_namespace" {
# # #   description = "Namespace where CNI Metrics Helper is deployed"
# # #   value       = module.cni_metrics_helper_plugin.cni_metrics_helper_namespace
# # # }

# # # output "cni_metrics_helper_release_name" {
# # #   description = "Name of the CNI Metrics Helper Helm release"
# # #   value       = module.cni_metrics_helper_plugin.cni_metrics_helper_release_name
# # # }

# # # output "cni_metrics_helper_status" {
# # #   description = "Status of the CNI Metrics Helper Helm release"
# # #   value       = module.cni_metrics_helper_plugin.cni_metrics_helper_status
# # # }

# # # output "cni_metrics_helper_version" {
# # #   description = "Version of CNI Metrics Helper installed"
# # #   value       = module.cni_metrics_helper_plugin.cni_metrics_helper_version
# # # }

# # # CloudZero Agent Plugin Outputs
# # output "cloudzero_enabled" {
# #   description = "Whether CloudZero agent is enabled"
# #   value       = module.cloudzero_agent_plugin.cloudzero_enabled
# # }

# # output "cloudzero_namespace" {
# #   description = "Namespace where CloudZero agent is deployed"
# #   value       = module.cloudzero_agent_plugin.cloudzero_namespace
# # }

# # output "cloudzero_release_name" {
# #   description = "Name of the CloudZero Helm release"
# #   value       = module.cloudzero_agent_plugin.cloudzero_release_name
# # }

# # output "cloudzero_status" {
# #   description = "Status of the CloudZero Helm release"
# #   value       = module.cloudzero_agent_plugin.cloudzero_status
# # }

# # output "cloudzero_version" {
# #   description = "Version of CloudZero agent installed"
# #   value       = module.cloudzero_agent_plugin.cloudzero_version
# # }

# # output "cloudzero_chart_version" {
# #   description = "CloudZero Helm chart version"
# #   value       = module.cloudzero_agent_plugin.cloudzero_chart_version
# # }

# # output "cloudzero_docker_registry_secret_created" {
# #   description = "Whether Docker registry pull secret was created for CloudZero"
# #   value       = module.cloudzero_agent_plugin.docker_registry_secret_created
# # }