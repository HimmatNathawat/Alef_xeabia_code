output "kube_api_server" {
  value = data.azurerm_kubernetes_cluster.cluster.kube_config[0].host
  sensitive = true
}

output "authentication_status" {
  value = "AKS authentication succeeded and Terraform can access the Kubernetes API"
}

output "test_configmap_name" {
  value = kubernetes_config_map.auth_check.metadata[0].name
}

output "azure_authenticated_identity" {
  value = {
    client_id    = data.azurerm_client_config.current.client_id
    object_id    = data.azurerm_client_config.current.object_id
    tenant_id    = data.azurerm_client_config.current.tenant_id
    subscription = data.azurerm_client_config.current.subscription_id
  }
}


