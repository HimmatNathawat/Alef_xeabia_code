module "namespace" {
  source                   = "../../../../module/azure/aks-namespaces"
  create_custom_namespaces = true
  managed_namespaces       = local.managed_namespaces
  depends_on               = [module.aks_cluster]
}

module "soda_plugin" {
  source                          = "../../../../module/azure/aks-plugins/soda"
  enable_soda                     = true
  soda_helm_release_name          = "soda-connector-bg-nprod"
  soda_helm_repository            = "https://helm.soda.io/soda-agent/"
  soda_namespace                  = "soda"
  soda_chart_name                 = "soda-agent"
  soda_values_file                = "./plugins/soda.yaml"
  soda_api_key_id_secret_name     = data.azurerm_key_vault_secret.soda-api-key-id.value
  soda_api_key_secret_secret_name = data.azurerm_key_vault_secret.soda-api-key-secret.value
  aks_cluster_dependency          = module.aks_cluster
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
  namespace              = "skooner"
  create_namespace       = true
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