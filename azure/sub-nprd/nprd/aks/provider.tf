# Provider configuration for AKS
terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
    kubectl = {
      source  = "alekc/kubectl"
      version = "~> 2.0"
    }
    flux = {
      source  = "fluxcd/flux"
      version = "~> 0.25"
    }

  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
  }
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
}

# Azure AD Provider
provider "azuread" {
  # Configuration is handled by Azure CLI authentication
}

# Kubernetes Provider
provider "kubernetes" {
  host                   = data.azurerm_kubernetes_cluster.cluster.kube_config[0].host
  cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.cluster.kube_config[0].cluster_ca_certificate)
 
  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "kubelogin"
    args        = [
      "get-token",
      "--environment", "azure",
      "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630", # default AKS server app ID
      "--client-id", "80faf920-1908-4b52-b5ef-a8e7bedfc67a",
      "--tenant-id", "97c32ec2-864a-4712-8005-5b73ff0a8934"   # replace with your AAD client ID if custom
    ]
  }
}
 
# Helm Provider
provider "helm" {
  kubernetes = {
    host                   = data.azurerm_kubernetes_cluster.cluster.kube_config[0].host
    cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.cluster.kube_config[0].cluster_ca_certificate)
 
    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "kubelogin"
      args        = [
        "get-token",
        "--environment", "azure",
        "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630", # default AKS server app ID
        "--client-id", "80faf920-1908-4b52-b5ef-a8e7bedfc67a",
        "--tenant-id", "97c32ec2-864a-4712-8005-5b73ff0a8934"   # replace with your AAD client ID if custom
      ]
    }
  }
}

provider "kubectl" {
  host                   = data.azurerm_kubernetes_cluster.cluster.kube_config[0].host
  cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.cluster.kube_config[0].cluster_ca_certificate)
 
    exec {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "kubelogin"
      args        = [
        "get-token",
        "--environment", "azure",
        "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630", # default AKS server app ID
        "--client-id", "80faf920-1908-4b52-b5ef-a8e7bedfc67a",
        "--tenant-id", "97c32ec2-864a-4712-8005-5b73ff0a8934"   # replace with your AAD client ID if custom
      ]
    }
}

provider "azurerm" {
  alias = "connectivity"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"  # Replace with actual Non-Prod subscription ID
  features {}
}

# -------------------------------------------------------------------
# Provider Configuration for DevOps Subscription
# -------------------------------------------------------------------
provider "azurerm" {
  alias           = "devops"
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5"
  features {}
}
