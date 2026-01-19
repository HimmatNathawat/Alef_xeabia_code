# =============================================================================
# AKS PLUGINS CONFIGURATION - QA Environment
# =============================================================================
# This file contains all plugin module configurations for the QA AKS cluster
# Separated from main.tf for better organization and maintainability

## Ingress Load Balancer via Helm chart (ingress-nginx)
module "ingress_controller" {
  source                      = "../../../../module/azure/aks-plugins/ingress-controller-helm"
  enable_ingress_controller   = true
  ingress_helm_release_name   = "ingress-nginx"
  ingress_helm_repository     = "https://kubernetes.github.io/ingress-nginx"
  ingress_helm_chart          = "ingress-nginx"
  ingress_helm_values_file    = "${path.module}/plugins/ingress-basic.yaml"
  ingress_grant_cluster_admin = false
  ingress_namespace           = "ingress-nginx"
  aks_cluster_dependency      = module.aks_cluster
  depends_on = [
    module.aks_cluster
  ]
}

# -------------------------------------------------------------------
# Root Module: Deploy FluxCD for GitOps with Multiple GitHub Repositories
# -------------------------------------------------------------------
module "fluxcd_plugin" {
  source = "../../../../module/azure/aks-plugins/fluxcd"

  # AKS
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.qa_rg.name
  aks_cluster_dependency = module.aks_cluster

  # Flux
  install_fluxcd      = true
  fluxcd_version      = "2.14.1"
  fluxcd_sync_version = "1.10.0"
  fluxcd_namespace    = "flux-system"

  # GitHub
  github_organization = "AlefEducation"
  use_ssh_auth        = true
  github_known_host   = data.azurerm_key_vault_secret.github_known_host.value

  # All app repositories
  repositories = {
    "ccl-perf" = {
      gitrepo  = "alef-shared-stack"
      branch   = "azure_migration"
      path     = "ccl-perf"
      interval = "1m"
      include  = []
    }
    "file-service-qa" = {
      gitrepo  = "alef-shared-stack"
      branch   = "azure_migration"
      path     = "file-service-qa"
      interval = "1m"
      include  = []
    }
    "super-admin-perf" = {
      gitrepo  = "alef-shared-stack"
      branch   = "azure_migration"
      path     = "super-admin-perf"
      interval = "1m"
      include  = []
    }
    "guardian-qa" = {
      gitrepo  = "alef-shared-stack"
      branch   = "azure_migration"
      path     = "guardian"
      interval = "1m"
      include  = []
    }
    "emarking-perf" = {
      gitrepo  = "alef-shared-stack"
      branch   = "azure_migration"
      path     = "emarking-perf"
      interval = "1m"
      include  = []
    }
  }

  # Map every namespace to its Git repo
  namespace_repo_mapping = {
    "ccl-perf"         = "ccl-perf"
    "file-service-qa"  = "file-service-qa"
    "super-admin-perf" = "super-admin-perf"
    "guardian"         = "guardian-qa"
    "emarking-perf"    = "emarking-perf"
  }
  flux_sync_base_gitrepo = []
  # Namespaces created
  namespaces = toset([
    "ccl-perf",
    "file-service-qa",
    "super-admin-perf",
    "guardian",
    "emarking-perf"
  ])

  # Kustomization defaults
  kustomization_config = {
    timeout        = "5m"
    retry_interval = "30s"
    prune          = true
    wait           = false
    force          = false
  }

  tags = local.k8s_labels

  depends_on = [module.aks_cluster]
}


# # -------------------------------------------------------------------
# # Linkerd Service Mesh
# # -------------------------------------------------------------------
module "linkerd_plugin" {
  source = "../../../../module/azure/aks-plugins/linkerd"

  install_linkerd                    = true
  linkerd_crd_helm_version           = "1.8.0"
  linkerd_control_plane_helm_version = "1.9.0"
  linkerd_values_file                = ""

  aks_cluster_dependency = module.aks_cluster

  depends_on = [module.aks_cluster]
}

# # --------------------------------------Skooner-----------------------------
# # Datadog Agent
# # -------------------------------------------------------------------
# module "datadog_plugin" {
#   source = "../../../../module/azure/aks-plugins/datadog"

#   install_datadog        = true
#   chart_version          = "3.68.2"
#   datadog_values_file    = "${path.module}/plugins/datadog-values.yaml"
#   datadog_api_key        = data.azurerm_key_vault_secret.datadog_api_key.value
#   datadog_app_key        = data.azurerm_key_vault_secret.datadog_app_key.value
#   datadog_site           = "datadoghq.eu"
#   logs_enabled           = true
#   apm_enabled            = true
#   process_agent_enabled  = true

#   aks_cluster_dependency = [module.aks_cluster]

#   depends_on = [module.aks_cluster]
# }

# # -------------------------------------------------------------------
# # Gremlin Chaos Engineering Agent
# # -------------------------------------------------------------------
# module "gremlin_plugin" {
#   source = "../../../../module/azure/aks-plugins/gremlin"

#   install_gremlin         = false
#   helm_release_name       = "gremlin"
#   helm_repository         = "https://helm.gremlin.com/"
#   chart_name              = "gremlin"
#   chart_version           = "0.9.0"
#   namespace               = "gremlin"
#   create_namespace        = false
#   gremlin_values_file     = "${path.module}/plugins/gremlin-values.yaml"
#   gremlin_team_secret     = length(data.azurerm_key_vault_secret.gremlin_team_secret) > 0 ? data.azurerm_key_vault_secret.gremlin_team_secret[0].value : ""
#   gremlin_team_secret_key = "gremlin.secret.teamSecret"
# }

# # -------------------------------------------------------------------
# # Root Module: Deploy Skooner Kubernetes Dashboard
# # -------------------------------------------------------------------
module "skooner_plugin" {
  source = "../../../../module/azure/aks-plugins/skooner"

  # Enable / Disable Skooner
  enable_skooner = true

  # Helm Configuration
  skooner_release_name   = "skooner"
  skooner_helm_repo_name = "https://charts.christianhuth.de"
  skooner_version        = "0.1.0"
  skooner_values_file    = "${path.module}/plugins/skooner-values.yaml"

  # Namespace for Skooner
  namespace = "kube-system"

  # Helm Deployment Configuration
  create_namespace = false
  wait             = true
  timeout          = 300
  replace          = true
  force_update     = true

  # Azure-style Tags
  tags = {
    "Environment" = "qa"
    "Project"     = "AlefEducation"
    "ManagedBy"   = "terraform"
    "CreatedBy"   = "aks-module"
    "Purpose"     = "kubernetes-dashboard"
    "Component"   = "skooner"
    "Owner"       = "devops-team"
  }

  aks_cluster_dependency = [module.aks_cluster]
}

# # -------------------------------------------------------------------
# # Root Module: Deploy External-Secrets Operator for Secret Management
# # -------------------------------------------------------------------
module "external_secrets_plugin" {
  source = "../../../../module/azure/aks-plugins/external-secrets"

  # Installation Control
  install_external_secrets = true

  # AKS Configuration
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.qa_rg.name
  aks_cluster_dependency = module.aks_cluster

  # External-Secrets Configuration
  helm_release_name        = "external-secrets"
  external_secrets_version = "0.20.2"
  namespace                = "external-secrets"
  create_namespace         = true

  # Use custom values from local YAML file in plugins directory
  custom_values_file = "${path.module}/plugins/external.yaml"

  # Tags
  tags       = local.k8s_labels
  depends_on = [module.aks_cluster]
}

# # -------------------------------------------------------------------
# # Root Module: Deploy Kyverno Policy Engine for AKS
# # -------------------------------------------------------------------
module "kyverno_plugin" {
  source = "../../../../module/azure/aks-plugins/kyverno"

  # Installation Control
  install_kyverno       = true
  install_policies      = false
  enable_notation_azure = false

  # AKS Configuration
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.qa_rg.name
  aks_cluster_dependency = module.aks_cluster

  # Kyverno Configuration
  namespace                      = "kyverno"
  namespace_create               = true
  kyverno_chart_version          = "3.3.0"
  kyverno_policies_chart_version = "3.3.0"

  # Custom Values Files
  custom_values_file          = "${path.module}/plugins/kyverno-values.yaml"
  custom_policies_values_file = "${path.module}/plugins/kyverno-policies-values.yaml"

  # Policy Configuration
  allowed_registries = [
    "mcr.microsoft.com",
    "docker.io",
    "ghcr.io",
    "quay.io"
  ]

  //validationFailureAction = "Audit"

  namespaces_ignored = [
    "kube-system",
    "kube-public",
    "kube-node-lease",
    "kyverno",
    "flux-system",
    "external-secrets"
  ]

  # Azure Specific Configuration
  # acr_endpoint                      = ""
  # azure_workload_identity_client_id = ""
  # azure_signer_id                   = ""

  # Tags
  tags = local.k8s_labels
}

# # -------------------------------------------------------------------
# # External DNS Plugin
# # -------------------------------------------------------------------
# module "external_dns_plugin" {
#   source = "../../../../module/azure/aks-plugins/external-dns"

#   # Installation Control
#   install_external_dns = true

#   # AKS Configuration
#   aks_cluster_dependency              = module.aks_cluster
#   vmss_identity_assignment_dependency = module.aks_cluster.vmss_identity_assigned

#   # External DNS Configuration
#   external_dns_release_name = "external-dns"
#   external_dns_repository   = "https://kubernetes-sigs.github.io/external-dns"
#   external_dns_version      = "1.14.5"
#   namespace                 = "kube-system"
#   create_namespace          = false

#   # Values File Configuration
#   external_dns_values_file = "${path.module}/plugins/external-dns-values.yaml"

#   # Deployment Configuration
#   wait_for_deployment = false
#   helm_timeout        = 300
#   force_update        = true
#   recreate_pods       = false

#   # Azure ConfigMap Configuration for External-DNS
#   # All values must be explicitly passed from root module
#   create_azure_configmap       = true
#   azure_configmap_name         = "azure-config"
#   azure_configmap_namespace    = "kube-system"
#   azure_config_tenant_id       = data.azurerm_client_config.current.tenant_id
#   azure_config_subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Connectivity subscription for DNS zones
#   azure_config_resource_group  = "global-shared"                        # DNS zone resource group
#   # Use kubelet identity (agentpool managed identity) instead of cluster identity
#   azure_config_user_assigned_identity_id = module.aks_cluster.kubelet_identity_client_id
#   azure_config_use_managed_identity      = true
#   azure_config_use_workload_identity     = false
#   azure_config_cloud                     = "AzurePublicCloud"

#   # Federated Identity Credentials for External-DNS Workload Identity
#   # Using kubelet identity (agentpool managed identity) instead of cluster identity
#   create_federated_identity_credential          = true
#   federated_identity_credential_name            = "external-dns-fed-cred"
#   federated_identity_credential_namespace       = "kube-system"
#   federated_identity_credential_service_account = "external-dns"
#   federated_identity_credential_subject         = null # Auto-generated: system:serviceaccount:kube-system:external-dns
#   workload_identity_enabled                     = module.aks_cluster.workload_identity_enabled
#   oidc_issuer_enabled                           = module.aks_cluster.oidc_issuer_enabled
#   oidc_issuer_url                               = module.aks_cluster.oidc_issuer_url
#   managed_identity_id                           = module.aks_cluster.kubelet_identity_resource_id
#   # Kubelet identity (agentpool managed identity) is in the managed resource group, not the main resource group
#   resource_group_name = module.aks_cluster.kubelet_identity_resource_group_name
#   service_account_annotations = {
#     "azure.workload.identity/client-id" = module.aks_cluster.kubelet_identity_client_id
#   }
#   # Tags
#   tags = local.k8s_labels
# }

module "external_dns_plugin" {
  source = "../../../../module/azure/aks-plugins/external-dns"

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # Azure Configuration (required)
  dns_provider                  = "azure"
  azure_resource_group_id        = data.azurerm_resource_group.qa_rg.id
  azure_resource_group_location  = data.azurerm_resource_group.qa_rg.location
  # Subscription and tenant IDs are auto-detected from managed identity or client config

  # Workload Identity - Create Managed Identity
  workload_identity_name   = "external-dns-id-qa-ccl"
  use_workload_identity    = true
  create_workload_identity = true
  aks_oidc_issuer_url      = module.aks_cluster.oidc_issuer_url

  # DNS Zone Configuration for Role Assignment
  azure_dns_zone_id                 = data.azurerm_dns_zone.int_alefed_com.id
  assign_resource_group_reader_role = true


  # Custom Values File
  external_dns_values_file = "${path.module}/plugins/external-dns-values.yaml"

  # Tags
  tags       = local.tags
  depends_on = [module.aks_cluster]
}


# # -------------------------------------------------------------------
# # CloudZero Agent Plugin
# # -------------------------------------------------------------------
module "cloudzero_agent_plugin" {
  source = "../../../../module/azure/aks-plugins/cloudzero"

  # Installation Control
  install_cloudzero_agent = true

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # CloudZero Configuration
  cloudzero_release_name  = "cloudzero-agent"
  cloudzero_repository    = "https://cloudzero.github.io/cloudzero-charts"
  cloudzero_chart_version = "1.2.5"
  cloudzero_namespace     = "cloudzero"
  create_namespace        = true

  # CloudZero API Configuration
  cloudzero_api_key     = data.azurerm_key_vault_secret.cloudzero_api_key.value
  cluster_name          = module.aks_cluster.cluster_name
  azure_subscription_id = data.azurerm_client_config.current.subscription_id
  azure_region          = module.aks_cluster.location

  # Docker Registry Secret Configuration
  create_docker_registry_secret = false
  # docker_registry_secret_name   = "dockerregistrypullsecret"
  # docker_registry_config_json   = data.azurerm_key_vault_secret.docker-secret.value

  # Values File Configuration
  cloudzero_values_file = "${path.module}/plugins/cloudzero-values.yaml"

  # Deployment Configuration
  wait_for_deployment = false
  helm_timeout        = 300
  force_update        = true
  replace             = true
  recreate_pods       = false

  # Tags
  tags = local.k8s_labels
}

# # -------------------------------------------------------------------
# # CloudZero Agent Deployment Scaling
# # Scale up to 2 replicas to allow node drains without PDB blocking
# # Using kubectl_manifest to patch the deployment (strategic merge)
# # This will update only the replicas field without conflicting with Helm
# # -------------------------------------------------------------------
resource "kubectl_manifest" "cloudzero_agent_server_scale" {
  depends_on = [module.cloudzero_agent_plugin]

  yaml_body = yamlencode({
    apiVersion = "apps/v1"
    kind       = "Deployment"
    metadata = {
      name      = "cloudzero-agent-server"
      namespace = "cloudzero"
    }
    spec = {
      replicas = 2 # Scale to 2 replicas so PDB allows eviction during node drains
    }
  })

  wait = true
}


# -------------------------------------------------------------------
# Node exporter Agent Deployment Scaling
# -------------------------------------------------------------------

module "node_exporter_plugin" {
  source = "../../../../module/azure/aks-plugins/node-exporter"

  # Installation Control
  install_node_exporter = true

  # AKS Configuration
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.qa_rg.name
  aks_cluster_dependency = module.aks_cluster

  # Node Exporter Configuration
  helm_release_name     = "node-exporter"
  node_exporter_version = "4.44.0"
  namespace             = "monitoring"
  create_namespace      = true

  # ServiceMonitor Configuration (enable if using Prometheus Operator)
  enable_service_monitor    = false # Set to true if using kube-prometheus-stack
  service_monitor_namespace = "monitoring"
  service_monitor_interval  = "15s"

  # Use custom values from local YAML file in plugins directory
  custom_values_file = "${path.module}/plugins/node-exporter-values.yaml"

  # Tags
  tags = local.k8s_labels
}

module "kube_state_metrics_plugin" {
  source                               = "../../../../module/azure/aks-plugins/kube_state_metrics"
  enable_kube_state_metrics            = true
  aks_cluster_dependency               = module.aks_cluster
  kube_state_metrics_helm_release_name = "kube-state-metrics"
  kube_state_metrics_namespace_name    = "kube-system"
  kube_state_metrics_chart_version     = "5.16.0"
  kube_state_metrics_chart_repository  = "https://prometheus-community.github.io/helm-charts"
  kube_state_metrics_chart_name        = "kube-state-metrics"
  depends_on = [
    module.aks_cluster
  ]
}
