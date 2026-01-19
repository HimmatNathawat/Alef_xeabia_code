resource "kubernetes_namespace" "monitoring" {
  count = var.install_node_exporter ? 1 : 0

  metadata {
    name = "monitoring"
    labels = {
      "app.kubernetes.io/managed-by" = "terraform"
      "environment"                  = "prod"
      "owner"                        = "devops-team"
      "project"                      = "aks-migration"
      "purpose"                      = "prod-infrastructure"
      "build"                        = "iac"
      "data-classification"          = "non-pii"
      "crown-jewel"                  = "yes"
      "bia"                          = "medium"
      "modified-by"                  = "terraform"
    }
  }
}


# Install Prometheus Node Exporter via Helm
resource "helm_release" "node_exporter" {
  count      = var.install_node_exporter ? 1 : 0
  name       = "node-exporter"
  repository = "https://prometheus-community.github.io/helm-charts" # directly use repo URL
  chart      = "prometheus-node-exporter"
  version    = var.node_exporter_version
  namespace  = "monitoring"

  depends_on = [kubernetes_namespace.monitoring]

  # Wait until deployment is ready
  wait    = true
  timeout = 300
}