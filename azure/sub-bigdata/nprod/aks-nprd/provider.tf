# Provider configuration for AKS
terraform {
  //required_version = ">= 1.0"
  required_version = "= 1.10.6"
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
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4"
}

# Azure AD Provider
provider "azuread" {
  # Configuration is handled by Azure CLI authentication
}
provider "helm" {
  kubernetes = {
    host                   = module.aks_cluster.kube_config_host
    cluster_ca_certificate = base64decode(module.aks_cluster.kube_config_cluster_ca_certificate)
    exec = {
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
}

provider "kubernetes" {
  host                   = module.aks_cluster.kube_config_host
  cluster_ca_certificate = base64decode(module.aks_cluster.kube_config_cluster_ca_certificate)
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

provider "azurerm" {
  alias           = "connectivity"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Replace with actual Non-Prod subscription ID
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

provider "azurerm" {
  alias           = "sub-nprd"
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
  features {}
}