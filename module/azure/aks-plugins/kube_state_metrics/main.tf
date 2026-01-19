resource "helm_release" "kube_state_metrics" {
  count      = var.enable_kube_state_metrics ? 1 : 0
  name       = var.kube_state_metrics_helm_release_name
  repository = var.kube_state_metrics_chart_repository
  chart      = var.kube_state_metrics_chart_name
  version    = var.kube_state_metrics_chart_version
  namespace  = var.kube_state_metrics_namespace_name
  depends_on = [var.aks_cluster_dependency]
}
