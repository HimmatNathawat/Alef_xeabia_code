resource "helm_release" "strimzi_kafka_operator" {
  name             = var.strimzi_helm_release_name
  repository       = var.strimzi_chart_repository
  chart            = var.strimzi_chart_name
  version          = var.strimzi_chart_version != "" ? var.strimzi_chart_version : null
  namespace        = var.strimzi_namespace
  create_namespace = var.create_namespace

  # Optional values file
  values = var.strimzi_helm_values_file != "" ? [file(var.strimzi_helm_values_file)] : []

  # Optional set values for watchNamespaces
  set = var.watch_namespaces != null && length(var.watch_namespaces) > 0 ? [
    {
      name  = "watchNamespaces"
      value = "{${join(",", var.watch_namespaces)}}"
    }
  ] : []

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

