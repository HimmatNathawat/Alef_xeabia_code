module "namespace" {
  source                   = "../../../../module/azure/aks-namespaces"
  create_custom_namespaces = true
  managed_namespaces       = local.managed_namespaces
  depends_on               = [module.aks_cluster]
}

module "ingress_controller" {
  source                      = "../../../../module/azure/aks-plugins/ingress-controller-helm"
  enable_ingress_controller   = true
  ingress_helm_release_name   = "ingress-nginx"
  ingress_helm_repository     = "https://kubernetes.github.io/ingress-nginx"
  ingress_helm_chart          = "ingress-nginx"
  ingress_helm_values_file    = "${path.module}/plugins/ingress-values.yaml"
  ingress_grant_cluster_admin = false
  ingress_namespace           = "ingress-nginx"
  aks_cluster_dependency      = module.aks_cluster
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
  create_namespace       = false
  wait                   = true
  timeout                = 300
  replace                = false
  force_update           = false
  aks_cluster_dependency = module.aks_cluster
  tags = {
    "Environment" = "nprod"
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
module "node_exporter_plugin" {
  source                    = "../../../../module/azure/aks-plugins/node-exporter"
  install_node_exporter     = true
  cluster_name              = "aks-ibdaa-prod"
  resource_group_name       = data.azurerm_resource_group.rg-ibdaa-prod.name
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
module "datadog_plugin" {
  source                 = "../../../../module/azure/aks-plugins/datadog"
  install_datadog        = true
  chart_version          = "3.68.2"
  datadog_values_file    = "${path.module}/plugins/datadog-values.yaml"
  datadog_api_key        = data.azurerm_key_vault_secret.datadog_api_key.value
  datadog_site           = "datadoghq.eu"
  logs_enabled           = true
  apm_enabled            = true
  process_agent_enabled  = true
  aks_cluster_dependency = module.aks_cluster
  depends_on = [
    module.aks_cluster
  ]
}
# module "cloudzero" {
#   source                  = "../../../../module/azure/aks-plugins/cloudzero"
#   install_cloudzero_agent = true
#   # CloudZero Configuration
#   cloudzero_release_name  = "cloudzero-agent"
#   cloudzero_repository    = "https://cloudzero.github.io/cloudzero-charts"
#   cloudzero_chart_version = "1.2.5"
#   cloudzero_namespace     = "cloudzero"
#   create_namespace        = true
#   # CloudZero API Configuration
#   cloudzero_api_key     = data.azurerm_key_vault_secret.cloudzero_api_key.value
#   cluster_name          = "aks-ibdaa-prod"
#   azure_subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627"
#   azure_region          = data.azurerm_resource_group.rg-ibdaa-prod.location
#   # Docker Registry Secret Configuration
#   create_docker_registry_secret = false
#   docker_registry_secret_name   = "dockerregistrypullsecret"
#   docker_registry_config_json   = data.azurerm_key_vault_secret.docker-secret.value
#   # Values File Configuration
#   cloudzero_values_file  = "${path.module}/plugins/cloudzero-values.yaml"
#   aks_cluster_dependency = module.aks_cluster
#   # Deployment Configuration
#   wait_for_deployment = false
#   helm_timeout        = 300
#   force_update        = true
#   replace             = true
#   recreate_pods       = false
#   depends_on = [
#     module.aks_cluster
#   ]
# }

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
  azure_dns_zone_id              = data.azurerm_dns_zone.abjadiyat_com.id
  azure_resource_group_id         = data.azurerm_resource_group.rg-ibdaa-prod.id
  azure_resource_group_location   = data.azurerm_resource_group.rg-ibdaa-prod.location
  aks_oidc_issuer_url             = module.aks_cluster.oidc_issuer_url

  # Workload Identity Configuration - Separate identity for prod cluster
  create_workload_identity = true
  workload_identity_name   = "external-dns-identity-prod"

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
