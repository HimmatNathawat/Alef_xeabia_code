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
  skooner_release_name   = "skooner-nprod"
  skooner_helm_repo_name = "https://charts.christianhuth.de"
  skooner_version        = "0.1.0"
  skooner_values_file    = "${path.module}/plugins/skooner-values.yaml"
  namespace              = "kube-system"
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
  cluster_name              = "ibdaa-aks-nprd"
  resource_group_name       = "rg-ibdaa-nprod"
  aks_cluster_dependency    = module.aks_cluster
  helm_release_name         = "node-exporter"
  node_exporter_version     = "4.44.0"
  namespace                 = "monitoring"
  create_namespace          = false
  service_monitor_namespace = "monitoring"
  service_monitor_interval  = "15s"
  depends_on = [
    module.aks_cluster
  ]
}