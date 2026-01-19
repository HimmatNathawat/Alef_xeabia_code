provider "kubernetes" {
  host                   = data.azurerm_kubernetes_cluster.cluster.kube_config[0].host
  cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.cluster.kube_config[0].cluster_ca_certificate)
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "kubelogin"
    args = [
      "get-token",
      "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630",
      "--environment", "AzurePublicCloud",
      "--login", "spn"
    ]
  }
}

# 🔥 Test #1: Query Kubernetes API for namespaces
data "kubernetes_namespace" "default" {
  metadata {
    name = "default"
  }
}

# 🔥 Test #2: Create a temporary test resource
resource "kubernetes_config_map" "auth_check" {
  metadata {
    name      = "aks-auth-test"
    namespace = "default"
    annotations = {
      azure_identity_client_id = data.azurerm_client_config.current.client_id
      azure_identity_object_id = data.azurerm_client_config.current.object_id
    }
  }

  data = {
    status = "ok"
  }
}

