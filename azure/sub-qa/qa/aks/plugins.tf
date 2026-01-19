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
  ingress_helm_values_file    = "${path.module}/plugins/ingress-values.yaml"
  ingress_grant_cluster_admin = false
  ingress_helm_version        = "4.11.5"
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

  # AKS Configuration
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.qa_rg.name
  aks_cluster_dependency = module.aks_cluster

  # FluxCD Configuration
  install_fluxcd      = true
  fluxcd_version      = "2.14.1"
  fluxcd_sync_version = "1.10.0"
  fluxcd_namespace    = "flux-system"

  # GitHub Configuration
  github_organization = "AlefEducation"
  use_ssh_auth        = true
  github_known_host   = data.azurerm_key_vault_secret.github_known_host.value

  # Repository Configuration (QA specific)
  repositories = {
    "qa-uae" = {
      gitrepo  = "gitops-qa-manifests"
      branch   = "azure-migration"
      path     = "qa-uae"
      interval = "1m"
      include  = []
    }
  }


  # FluxCD Sync Base Git Repository Configuration
  flux_sync_base_gitrepo = []

  # Namespace Mapping
  namespace_repo_mapping = {
    "qa" = "qa-uae"
  }

  # Team Namespaces
  team_namespaces = {
    "qa" = "qa-uae"
  }

  # Ensure namespaces are created by the FluxCD module
  namespaces = toset(keys({
    qa = true
  }))

  # Kustomization Configuration (AWS Style - Simplified)
  kustomization_config = {
    timeout        = "5m"
    retry_interval = "30s"
    prune          = true
    wait           = false
    force          = false
  }

  # Tags (use Kubernetes-compliant labels)
  tags = local.k8s_labels

  depends_on = [module.aks_cluster]
}

# -------------------------------------------------------------------
# Linkerd Service Mesh
# -------------------------------------------------------------------
module "linkerd_plugin" {
  source = "../../../../module/azure/aks-plugins/linkerd"

  install_linkerd                    = true
  linkerd_crd_helm_version           = "1.8.0"
  linkerd_control_plane_helm_version = "1.9.0"
  linkerd_values_file                = ""

  aks_cluster_dependency = module.aks_cluster

  depends_on = [module.aks_cluster]
}

# -------------------------------------------------------------------
# Datadog Agent
# -------------------------------------------------------------------
module "datadog_plugin" {
  source = "../../../../module/azure/aks-plugins/datadog"

  install_datadog       = true
  chart_version         = "3.68.2"
  datadog_values_file   = "${path.module}/plugins/datadog-values.yaml"
  datadog_api_key       = data.azurerm_key_vault_secret.datadog_api_key.value
  datadog_app_key       = data.azurerm_key_vault_secret.datadog_app_key.value
  datadog_site          = "datadoghq.eu"
  logs_enabled          = true
  apm_enabled           = true
  process_agent_enabled = true

  aks_cluster_dependency = [module.aks_cluster]

  depends_on = [module.aks_cluster]
}

# -------------------------------------------------------------------
# Gremlin Chaos Engineering Agent
# -------------------------------------------------------------------
module "gremlin_plugin" {
  source = "../../../../module/azure/aks-plugins/gremlin"

  install_gremlin         = false
  helm_release_name       = "gremlin"
  helm_repository         = "https://helm.gremlin.com/"
  chart_name              = "gremlin"
  chart_version           = "0.9.0"
  namespace               = "gremlin"
  create_namespace        = false
  gremlin_values_file     = "${path.module}/plugins/gremlin-values.yaml"
  gremlin_team_secret     = length(data.azurerm_key_vault_secret.gremlin_team_secret) > 0 ? data.azurerm_key_vault_secret.gremlin_team_secret[0].value : ""
  gremlin_team_secret_key = "gremlin.secret.teamSecret"
}

# -------------------------------------------------------------------
# Root Module: Deploy Skooner Kubernetes Dashboard
# -------------------------------------------------------------------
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

# -------------------------------------------------------------------
# Root Module: Deploy External-Secrets Operator for Secret Management
# -------------------------------------------------------------------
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
  custom_values_file = "${path.module}/plugins/external-secrets-values.yaml"

  # Tags
  tags       = local.k8s_labels
  depends_on = [module.aks_cluster]
}

# -------------------------------------------------------------------
# Root Module: Deploy Kyverno Policy Engine for AKS
# -------------------------------------------------------------------
module "kyverno_plugin" {
  source = "../../../../module/azure/aks-plugins/kyverno"

  # Installation Control
  install_kyverno  = true # Set to true to enable Kyverno
  install_policies = true # Set to true to install Kyverno policies
  # Disabled: Using Kyverno built-in verifyImages instead of separate service
  # Reference: https://nirmata.com/2023/10/13/simplify-image-verification-with-kyverno-and-azure-ad-workload-identity-on-aks/
  enable_notation_azure = false
  # create_azure_notation_tls_secret = true 
  # azure_notation_tls_cert          = filebase64("${path.module}/plugins/notation.crt")
  # azure_notation_tls_key           = filebase64("${path.module}/plugins/notation.key")
  # AKS Configuration
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.qa_rg.name
  aks_cluster_dependency = module.aks_cluster

  # Kyverno Configuration
  namespace                      = "kyverno"
  namespace_create               = true # Create namespace automatically
  kyverno_chart_version          = "3.6.0"
  kyverno_policies_chart_version = "3.6.0"

  # Custom Values Files (optional)
  custom_values_file          = "${path.module}/plugins/kyverno-values.yaml"          # Use custom values
  custom_policies_values_file = "${path.module}/plugins/kyverno-policies-values.yaml" # Use custom policy values
  # Disabled: No longer using separate notation service
  # custom_trust_policy_file      = "${path.module}/plugins/kyverno-trust-policy.yaml"
  # custom_azure_notation_sa_file = "${path.module}/plugins/kyverno-azure-notation-sa.yaml"
  # custom_azure_notation_file    = "${path.module}/plugins/kyverno-azure-notation.yaml"
  # custom_trust_store_file       = "${path.module}/plugins/kyverno-trust-store.yaml"
  # azure_notation_namespace      = "kyverno-notation-azure"

  # Azure Notation Service Account Configuration (no longer needed - using built-in)
  # azure_notation_sa_name                  = "kyverno-notation-azure"
  # azure_notation_sa_namespace             = "kyverno-notation-azure"
  # azure_notation_sa_client_id              = "d37335d9-8df1-449e-aa6b-b2661636d574"  # Using AKS cluster managed identity
  # azure_notation_sa_workload_identity_use = "true"
  # Policy Configuration
  allowed_registries = [
    "mcr.microsoft.com",
    "docker.io",
    "ghcr.io",
    "quay.io"
  ]

  # Kyverno Policy Resources Configuration
  # ConfigMap for allowed base images (required by allowed-base-images policy)
  create_baseimages_configmap = true
  # baseimages_configmap_file   = "${path.module}/plugins/baseimages.json"
  # Alternative: use baseimages_allowed_list variable
  baseimages_allowed_list = [
    "docker.io/library/alpine:*",
    "docker.io/library/ubuntu:*",
    "docker.io/library/debian:*",
    "mcr.microsoft.com/*",
    "ghcr.io/*",
    "quay.io/*",
    "alefdevopsacrprd.azurecr.io/*"
  ]

  # Secret for image signing public key
  # DISABLED - Using Ratify for image verification instead of Kyverno
  # create_image_signing_secret = true
  # Fetch certificate from Key Vault and extract public key
  # The certificate is stored in Key Vault as both a certificate and a secret (with same name: alef-image-sign-self-cert)
  # The secret contains the full certificate in PEM format
  # We extract the public key from it using openssl (via external data source)
  # The public key is extracted and provided in PEM format for Cosign verification
  # image_signing_public_key = data.external.extracted_public_key.result.public_key

  namespaces_ignored = [
    "kube-system",
    "kube-public",
    "kube-node-lease",
    "kyverno",
    "flux-system",
    "external-secrets"
  ]

  # Federated Identity Credentials for Workload Identity
  create_federated_identity_credentials = true
  aks_oidc_issuer_url                    = module.aks_cluster.oidc_issuer_url
  managed_identity_resource_id           = data.azurerm_user_assigned_identity.kyverno_managed_identity.id

  # Tags
  tags = local.k8s_labels
}

# -------------------------------------------------------------------
# External DNS Plugin
# -------------------------------------------------------------------
module "external_dns_plugin" {
  source = "../../../../module/azure/aks-plugins/external-dns"

  aks_cluster_dependency = module.aks_cluster

  # Azure Configuration (required)
  dns_provider                  = "azure"
  azure_resource_group_id        = data.azurerm_resource_group.qa_rg.id
  azure_resource_group_location  = data.azurerm_resource_group.qa_rg.location
  # Subscription and tenant IDs are auto-detected from managed identity or client config

  # Workload Identity - Create Managed Identity
  use_workload_identity             = true
  create_workload_identity          = true
  azure_workload_identity_client_id = "9e7f1b33-2a92-46a9-809a-ddab8c3e67f9" # Use existing managed identity client ID
  aks_oidc_issuer_url               = module.aks_cluster.oidc_issuer_url

  # DNS Zone Configuration for Role Assignment
  azure_dns_zone_id                 = data.azurerm_dns_zone.int_alefed_com.id
  assign_resource_group_reader_role = true

  # Custom Values File
  external_dns_values_file = "${path.module}/plugins/external-dns-values.yaml"

  # Tags
  tags       = local.tags
  depends_on = [module.aks_cluster]
}

# -------------------------------------------------------------------
# CloudZero Agent Plugin
# -------------------------------------------------------------------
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
  create_docker_registry_secret = true
  docker_registry_secret_name   = "dockerhubregistrypullsecret"
  docker_registry_config_json   = data.azurerm_key_vault_secret.dockerhub_registry_config_json.value //data.azurerm_key_vault_secret.docker-secret.value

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

  depends_on = [module.aks_cluster]
}