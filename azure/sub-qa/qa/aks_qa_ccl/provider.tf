# # Provider configuration for AKS
# terraform {
#   //required_version = "= 1.10.6"
#   required_version = ">= 1.0"
#   required_providers {
#     azurerm = {
#       source  = "hashicorp/azurerm"
#       version = "~> 4.0"
#     }
#     azuread = {
#       source  = "hashicorp/azuread"
#       version = "~> 2.0"
#     }
#     tls = {
#       source  = "hashicorp/tls"
#       version = "~> 3.0"
#     }
#     kubernetes = {
#       source  = "hashicorp/kubernetes"
#       version = "~> 2.0"
#     }
#     helm = {
#       source  = "hashicorp/helm"
#       version = "~> 3.0"
#     }
#     kubectl = {
#       source  = "alekc/kubectl"
#       version = "~> 2.0"
#     }
#     flux = {
#       source  = "fluxcd/flux"
#       version = "~> 0.25"
#     }
#   }
# }

# # Configure the Microsoft Azure Provider
# provider "azurerm" {
#   features {
#     resource_group {
#       prevent_deletion_if_contains_resources = false
#     }
#     key_vault {
#       purge_soft_delete_on_destroy    = true
#       recover_soft_deleted_key_vaults = true
#     }
#   }
#   subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
# }

# provider "azurerm" {
#   alias           = "connectivity"
#   subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
#   features {}
# }

# provider "azurerm" {
#   alias           = "devops"
#   subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5"
#   features {}
# }

# ##############################################
# # KUBERNETES PROVIDER (AZURE CLI AUTH)
# ##############################################
# provider "kubernetes" {
#   host                   = data.azurerm_kubernetes_cluster.cluster.kube_config[0].host
#   cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.cluster.kube_config[0].cluster_ca_certificate)

#   exec {
#     api_version = "client.authentication.k8s.io/v1beta1"
#     command     = "kubelogin"
#     args = [
#       "get-token",
#       "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630",
#       "--environment", "AzurePublicCloud",
#       "--login", "spn"
#     ]
#   }
# }

# ##############################################
# # HELM PROVIDER (AZURE CLI AUTH)
# ##############################################
# provider "helm" {
#   kubernetes = {
#     host                   = data.azurerm_kubernetes_cluster.cluster.kube_config[0].host
#     cluster_ca_certificate = base64decode(data.azurerm_kubernetes_cluster.cluster.kube_config[0].cluster_ca_certificate)

#     exec = {
#     api_version = "client.authentication.k8s.io/v1beta1"
#     command     = "kubelogin"
#     args = [
#       "get-token",
#       "--server-id", "6dae42f8-4368-4678-94ff-3960e28e3630",
#       "--environment", "AzurePublicCloud",
#       "--login", "spn"
#     ]
#   }
#   }
# }


# PROVIDER CONFIGURATION FOR AKS
terraform {
  required_version = "= 1.10.6"
  //required_version = ">= 1.0"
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

# AZURE PROVIDERS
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
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
}

provider "azurerm" {
  alias           = "connectivity"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  features {}
}

provider "azurerm" {
  alias           = "devops"
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5"
  features {}
}

##############################################
# KUBERNETES PROVIDER (PRIVATE CLUSTER - AAD AUTH)
##############################################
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

##############################################
# HELM PROVIDER (PRIVATE CLUSTER - AAD AUTH)
##############################################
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
provider "kubectl" {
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


