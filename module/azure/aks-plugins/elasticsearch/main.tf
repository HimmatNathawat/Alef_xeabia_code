resource "helm_release" "elasticsearch" {
  name             = var.elasticsearch_helm_release_name
  repository       = "https://helm.elastic.co"
  chart            = "elasticsearch"
  version          = var.elasticsearch_chart_version
  namespace        = var.elasticsearch_namespace
  create_namespace = var.create_namespace

  # Optional values file
  values = var.elasticsearch_helm_values_file != "" ? [file(var.elasticsearch_helm_values_file)] : []

  # Upgrade-safe behavior
  atomic          = var.atomic
  wait            = var.wait
  timeout         = var.helm_timeout
  cleanup_on_fail = var.cleanup_on_fail

  # Deployment options
  force_update  = var.force_update
  recreate_pods = var.recreate_pods
  replace       = var.replace

  depends_on = [var.aks_cluster_dependency]
}

