resource "helm_release" "soda" {
  count      = var.enable_soda ? 1 : 0
  name       = var.soda_helm_release_name
  repository = var.soda_helm_repository
  chart      = var.soda_chart_name
  namespace  = var.soda_namespace
  values     = [file(var.soda_values_file)]
  set_sensitive = [{
    name  = "soda.apikey.id"
    value = "${var.soda_api_key_id_secret_name}"
    }, {
    name  = "soda.apikey.secret"
    value = "${var.soda_api_key_secret_secret_name}"
  }]
  timeout    = 180
  depends_on = [var.aks_cluster_dependency]
}

