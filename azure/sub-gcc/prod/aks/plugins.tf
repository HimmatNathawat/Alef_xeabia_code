module "ingress_controller" {
  source                    = "../../../../module/azure/aks-plugins/ingress-controller-helm"
  enable_ingress_controller = true
  ingress_helm_release_name = "ingress-nginx"
  ingress_helm_repository   = "https://kubernetes.github.io/ingress-nginx"
  ingress_helm_chart        = "ingress-nginx"
  # No custom values file for now; use chart defaults
  ingress_helm_values_file    = "${path.module}/plugins/ingress-values.yaml"
  ingress_grant_cluster_admin = false
  ingress_namespace           = "ingress-nginx"
  aks_cluster_dependency      = module.aks_cluster
  depends_on = [
    module.aks_cluster
  ]
}
# Datadog plugin temporarily disabled for local planning (depends on Key Vault secrets)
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

module "external_dns_plugin" {
  source = "../../../../module/azure/aks-plugins/external-dns"

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # External DNS Configuration
  external_dns_release_name = "external-dns"
  external_dns_repository   = "https://kubernetes-sigs.github.io/external-dns"
  external_dns_version      = "1.14.5"
  namespace                 = "kube-system"
  create_namespace          = true

  # Values File Configuration
  external_dns_values_file = "${path.module}/plugins/external-dns-values.yaml"

  # Azure DNS Configuration
  azure_dns_zone_id              = data.azurerm_dns_zone.gcc_alefed_com.id
  azure_resource_group_id         = data.azurerm_resource_group.rg-gcc.id
  azure_resource_group_location   = data.azurerm_resource_group.rg-gcc.location
  aks_oidc_issuer_url             = module.aks_cluster.oidc_issuer_url

  # Deployment Configuration
  wait_for_deployment = false
  helm_timeout        = 300
  force_update        = true
  recreate_pods       = false

  # Tags
  tags = local.tags
  depends_on = [
    module.aks_cluster
  ]
  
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
## Sealed-secrets plugin kept enabled (Helm-based, no kubernetes_manifest usage)
module "sealed_secrets_plugin" {
  source                           = "../../../../module/azure/aks-plugins/sealed_secrets"
  enable_sealed_secrets            = true
  aks_cluster_dependency           = module.aks_cluster
  sealed_secrets_helm_release_name = "sealed-secrets"
  sealed_secrets_namespace_name    = "kube-system"
  sealed_secrets_chart_version     = "2.15.0"
  sealed_secrets_chart_repository  = "https://bitnami-labs.github.io/sealed-secrets"
  sealed_secrets_chart_name        = "sealed-secrets"
  depends_on = [
    module.aks_cluster
  ]
}
module "skooner_plugin" {
  source                 = "../../../../module/azure/aks-plugins/skooner"
  enable_skooner         = true
  skooner_release_name   = "skooner"
  skooner_helm_repo_name = "https://charts.christianhuth.de"
  skooner_version        = "0.1.0"
  skooner_values_file    = "${path.module}/plugins/skooner-values.yaml"
  namespace              = "kube-system"
  create_namespace       = false
  wait                   = true
  timeout                = 300
  replace                = true
  force_update           = true
  aks_cluster_dependency = module.aks_cluster
  tags = {
    "Environment" = "gcc-prod"
    "Project"     = "AlefEducation"
    "ManagedBy"   = "terraform"
    "CreatedBy"   = "aks-module"
    "Purpose"     = "kubernetes-dashboard"
    "Component"   = "skooner"
    "Owner"       = "devops-team"
  }
  depends_on = [
    module.aks_cluster
  ]
}

module "external_secrets_plugin" {
  source = "../../../../module/azure/aks-plugins/external-secrets"

  install_external_secrets = true
  # AKS Configuration
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.rg-gcc.name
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

module "cloudzero_agent_plugin" {
  source = "../../../../module/azure/aks-plugins/cloudzero"

  # Installation Control
  install_cloudzero_agent = false

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # CloudZero Configuration
  cloudzero_release_name  = "cloudzero-agent"
  cloudzero_repository    = "https://cloudzero.github.io/cloudzero-charts"
  cloudzero_chart_version = "1.2.5"
  cloudzero_namespace     = "cloudzero"
  create_namespace        = false

  # CloudZero API Configuration
  cloudzero_api_key     = data.azurerm_key_vault_secret.cloudzero_api_key.value
  cluster_name          = module.aks_cluster.cluster_name
  azure_subscription_id = data.azurerm_client_config.current.subscription_id
  azure_region          = module.aks_cluster.location

  # Docker Registry Secret Configuration
  create_docker_registry_secret = false
  docker_registry_secret_name   = "dockerhubregistrypullsecret"
  docker_registry_config_json   = data.azurerm_key_vault_secret.dockerhub_registry_config_json.value

  # Values File Configuration
  cloudzero_values_file = "${path.module}/plugins/cloudzero-values.yaml"

  # Deployment Configuration
  wait_for_deployment = false
  helm_timeout        = 300
  force_update        = false  # Set to false to prevent replacing immutable Jobs
  replace             = false  # Set to false to prevent replacing immutable Jobs
  recreate_pods       = false

  # Tags
  tags = local.k8s_labels
   depends_on = [
    module.aks_cluster
  ]
}
module "node_exporter_plugin" {
  source                    = "../../../../module/azure/aks-plugins/node-exporter"
  install_node_exporter     = true
  cluster_name              = "aks-gcc"
  resource_group_name       = "rg-gcc"
  aks_cluster_dependency    = module.aks_cluster
  helm_release_name         = "node-exporter"
  node_exporter_version     = "4.44.0"
  namespace                 = "monitoring"
  create_namespace          = true
  service_monitor_namespace = "monitoring"
  service_monitor_interval  = "15s"
  depends_on = [
    module.aks_cluster
  ]
}

# -------------------------------------------------------------------
# Strimzi Kafka Operator Plugin
# -------------------------------------------------------------------
module "strimzi_kafka_operator" {
  source = "../../../../module/azure/aks-plugins/strimzi-kafka-operator"

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # Strimzi Configuration
  strimzi_helm_release_name = "strimzi-kafka-operator"
  strimzi_namespace         = "strimzi-operator"
  create_namespace          = true
  strimzi_chart_version     = "0.40.0"  # Supports Kafka 3.4-3.8
  strimzi_helm_values_file  = "${path.module}/plugins/strimzi-values.yaml"

  # Watch all namespaces (set to specific list if needed, e.g., ["kafka", "kafka-prod"])
  watch_namespaces = ["demo"]

  # Deployment Configuration
  atomic          = true
  wait            = true
  helm_timeout    = 600
  cleanup_on_fail = true
  force_update    = false
  recreate_pods   = false
  replace         = false

  depends_on = [
    module.aks_cluster
  ]
}

# -------------------------------------------------------------------
# Elasticsearch Plugin
# -------------------------------------------------------------------
module "elasticsearch_plugin" {
  source = "../../../../module/azure/aks-plugins/elasticsearch"

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # Elasticsearch Configuration
  elasticsearch_helm_release_name = "audit-trail-es-cluster"
  elasticsearch_namespace         = "demo"
  create_namespace                = false
  elasticsearch_chart_version     = "7.17.3"  # Uses policy/v1 for PodDisruptionBudget (K8s 1.33+ compatible)
  elasticsearch_helm_values_file  = "${path.module}/plugins/elasticsearch-values.yaml"

  # Deployment Configuration
  atomic          = true
  wait            = true
  helm_timeout    = 600
  cleanup_on_fail = true
  force_update    = false
  recreate_pods = false
  replace        = false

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
  resource_group_name    = data.azurerm_resource_group.rg-gcc.name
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
    "demo" = {
      gitrepo  = "gitops-prod-manifests"
      branch   = "master"
      path     = "demo"
      interval = "1m"
      include  = []
    },
    "schools" = {
      gitrepo  = "gitops-prod-manifests"
      branch   = "master"
      path     = "schools"
      interval = "1m"
      include  = []
    }
  }


  # FluxCD Sync Base Git Repository Configuration
  flux_sync_base_gitrepo = []

  # Namespace Mapping
  namespace_repo_mapping = {
    "demo"    = "demo"
    "schools" = "schools"
  }

  # Team Namespaces
  team_namespaces = {
    "demo"    = "demo"
    "schools" = "schools"
  }

  # Ensure namespaces are created by the FluxCD module
  namespaces = toset(keys({
    demo    = true
    schools = true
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
  # AKS Configuration
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.rg-gcc.name
  aks_cluster_dependency = module.aks_cluster

  # Kyverno Configuration
  namespace                      = "kyverno"
  namespace_create               = true # Create namespace automatically
  kyverno_chart_version          = "3.6.0"
  kyverno_policies_chart_version = "3.6.0"

  # Custom Values Files (optional)
  custom_values_file          = "${path.module}/plugins/kyverno-values.yaml"          # Use custom values
  custom_policies_values_file = "${path.module}/plugins/kyverno-policies-values.yaml" # Use custom policy values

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

  aks_cluster_dependency = module.aks_cluster

  depends_on = [module.aks_cluster]
}
