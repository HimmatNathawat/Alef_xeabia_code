resource "kubernetes_namespace" "datadog" {
  count = var.install_datadog && var.create_namespace ? 1 : 0

  metadata {
    name        = var.namespace
    annotations = var.namespace_annotations
    labels      = var.namespace_labels
  }
}


resource "helm_release" "helm_deploy_datadog" {
  depends_on = [
    kubernetes_namespace.datadog
  ]
  count      = var.install_datadog ? 1 : 0
  namespace  = var.namespace
  repository = "https://helm.datadoghq.com"
  version    = var.chart_version
  chart      = "datadog"
  name       = "datadog"

  # Load base values from file (if provided)
  values = [
    file(var.datadog_values_file != "" ? var.datadog_values_file : "${path.module}/aks-plugins/datadog/datadog-values.tpl")
  ]

  # Inject API and APP keys separately
  set = [
    {
      name  = "datadog.apiKey"
      value = tostring(var.datadog_api_key)
    },
    {
      name  = "datadog.appKey"
      value = tostring(var.datadog_app_key)
    }
  ]
}