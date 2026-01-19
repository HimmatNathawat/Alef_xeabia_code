# =============================================================================
# AKS PLUGINS CONFIGURATION
# =============================================================================
# This file contains all plugin module configurations for the AKS cluster
# Separated from main.tf for better organization and maintainability

## Ingress Load Balancer via module (raw manifest inside module)
module "ingress_controller" {
  source = "../../../../module/azure/aks-plugins/ingress-controller"

  manifest_file          = "${path.module}/plugins/ingress-basic.yaml"
  aks_cluster_dependency = module.aks_cluster
}

# -------------------------------------------------------------------
# Root Module: Deploy FluxCD for GitOps with Multiple GitHub Repositories
# -------------------------------------------------------------------
module "fluxcd_plugin" {
  source = "../../../../module/azure/aks-plugins/fluxcd"

  # AKS Configuration
  cluster_name         = module.aks_cluster.cluster_name
  resource_group_name  = data.azurerm_resource_group.nprd_rg.name
  aks_cluster_dependency = module.aks_cluster

  # FluxCD Configuration
  install_fluxcd       = true
  fluxcd_version       = "2.14.1"
  fluxcd_sync_version  = "1.10.0"
  fluxcd_namespace     = "flux-system"

  # GitHub Configuration
  github_organization  = "AlefEducation"
  use_ssh_auth        = true
  github_known_host    = data.azurerm_key_vault_secret.github_known_host.value

  # Repository Configuration - expanded set (RC repos commented out)
  repositories = {
    "bigdata" = {
      gitrepo  = "gitops-nonprod-bigdata"
      branch   = "master"
      path     = "bigdata"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "e2e" = {
      gitrepo  = "alef-gitops-e2e"
      branch   = "master"
      path     = "e2e"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "emarking-e2e" = {
      gitrepo  = "alef-gitops-e2e"
      branch   = "master"
      path     = "emarking-e2e"
      interval = "1m"
      include  = []
    }
    "emarking-rc" = {
      gitrepo  = "alef-shared-stack"
      branch   = "master"
      path     = "emarking-rc"
      interval = "1m"
      include  = []
    }
    "eagles" = {
      gitrepo  = "alef-gitops-eagles"
      branch   = "master"
      path     = "eagles"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "jackals" = {
      gitrepo  = "alef-gitops-jackals"
      branch   = "master"
      path     = "jackals"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "octopus" = {
      gitrepo  = "alef-gitops-octopus"
      branch   = "master"
      path     = "octopus"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "pandas" = {
      gitrepo  = "alef-gitops-pandas"
      branch   = "master"
      path     = "pandas"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "panthers" = {
      gitrepo  = "alef-gitops-panthers"
      branch   = "master"
      path     = "panthers"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "sharks" = {
      gitrepo  = "alef-gitops-sharks"
      branch   = "master"
      path     = "sharks"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "stingrays" = {
      gitrepo  = "alef-gitops-stingrays"
      branch   = "master"
      path     = "stingrays"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "storks" = {
      gitrepo  = "alef-gitops-storks"
      branch   = "master"
      path     = "storks"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "turtles" = {
      gitrepo  = "alef-gitops-turtles"
      branch   = "master"
      path     = "turtles"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "unicorns" = {
      gitrepo  = "alef-gitops-unicorns"
      branch   = "master"
      path     = "unicorns"
      interval = "1m"
      include  = [{
        fromPath        = "./base/alef-stack"
        repository_name = "alef-gitops"
        toPath          = "./base/alef-stack"
      }]
    }
    "ccl-e2e" = {
      gitrepo  = "alef-gitops-e2e"
      branch   = "master"
      path     = "ccl-e2e"
      interval = "1m"
      include  = [{
        fromPath        = "./base"
        repository_name = "alef-shared-stack"
        toPath          = "./base"
      }]
    }
    "ccl-jackals" = {
      gitrepo  = "alef-gitops-jackals"
      branch   = "master"
      path     = "ccl-jackals"
      interval = "1m"
      include  = [{
        fromPath        = "./base"
        repository_name = "alef-shared-stack"
        toPath          = "./base"
      }]
    }
    "ccl-unicorns" = {
      gitrepo  = "alef-gitops-unicorns"
      branch   = "master"
      path     = "ccl-unicorns"
      interval = "1m"
      include  = [{
        fromPath        = "./base/ccl"
        repository_name = "alef-shared-stack"
        toPath          = "./ccl-e2e"
      }]
    }
    "ccl-rc" = {
      gitrepo  = "alef-shared-stack"
      branch   = "master"
      path     = "ccl-rc"
      interval = "1m"
      include  = []
    }
    "ccl-sharks" = {
      gitrepo  = "alef-gitops-sharks"
      branch   = "master"
      path     = "ccl-sharks"
      interval = "1m"
      include  = [{
        fromPath        = "./base"
        repository_name = "alef-shared-stack"
        toPath          = "./base"
      }]
    }
    "super-admin-jackals" = {
      gitrepo  = "alef-gitops-jackals"
      branch   = "master"
      path     = "super-admin"
      interval = "1m"
      include  = [{
        fromPath        = "./base-super-admin/super-admin"
        repository_name = "alef-shared-stack"
        toPath          = "./base-super-admin/super-admin"
      }]
    }
    "super-admin-rc" = {
      gitrepo  = "alef-shared-stack"
      branch   = "master"
      path     = "super-admin-rc"
      interval = "1m"
      include  = [{
        fromPath        = "./base-super-admin/super-admin"
        repository_name = "alef-shared-stack"
        toPath          = "./base-super-admin/super-admin-rc"
      }]
    }
    "super-admin-e2e" = {
      gitrepo  = "alef-gitops-e2e"
      branch   = "master"
      path     = "super-admin-e2e"
      interval = "1m"
      include  = [{
        fromPath        = "./base-super-admin/super-admin"
        repository_name = "alef-shared-stack"
        toPath          = "./base-super-admin/super-admin"
      }]
    }
    "super-admin-sharks" = {
      gitrepo  = "alef-gitops-sharks"
      branch   = "master"
      path     = "super-admin"
      interval = "1m"
      include  = []
    }
    "ninjas" = {
      gitrepo  = "gitops-nonprod-manifests"
      branch   = "master"
      path     = "ninjas"
      interval = "1m"
      include  = []
    }
    "rc" = {
      gitrepo  = "gitops-nonprod-manifests"
      branch   = "master"
      path     = "rc"
      interval = "1m"
      include  = []
    }
    "preprod" = {
      gitrepo  = "gitops-preprod-manifests"
      branch   = "master"
      path     = "preprod"
      interval = "1m"
      include  = []
    }
  }

  # FluxCD Sync Base Git Repository Configuration
  flux_sync_base_gitrepo = [
    {
      name     = "alef-gitops"
      gitrepo  = "alef-gitops"
      branch   = "azure_migration"
      url      = "ssh://git@github.com/AlefEducation/alef-gitops.git"
      interval = "1m"
    },
    {
      name     = "alef-shared-stack"
      gitrepo  = "alef-shared-stack"
      branch   = "azure_migration"
      url      = "ssh://git@github.com/AlefEducation/alef-shared-stack.git"
      interval = "1m"
    }
  ]

  # Namespace Mapping - expanded to match enabled repositories
  namespace_repo_mapping = {
    "bigdata"              = "bigdata"
    "e2e"                  = "e2e"
    "emarking-e2e"         = "emarking-e2e"
    "emarking-rc"        = "emarking-rc"
    "eagles"               = "eagles"
    "jackals"              = "jackals"
    "octopus"              = "octopus"
    "pandas"               = "pandas"
    "panthers"             = "panthers"
    "sharks"               = "sharks"
    "stingrays"            = "stingrays"
    "storks"               = "storks"
    "turtles"              = "turtles"
    "unicorns"             = "unicorns"
    "ccl-e2e"              = "ccl-e2e"
    "ccl-jackals"          = "ccl-jackals"
    "ccl-unicorns"         = "ccl-unicorns"
    "ccl-rc"             = "ccl-rc"      
    "ccl-sharks"           = "ccl-sharks"
    "super-admin-jackals"  = "super-admin-jackals"
    "super-admin-rc"     = "super-admin-rc" 
    "super-admin-e2e"      = "super-admin-e2e"
    "super-admin-sharks"   = "super-admin-sharks"
    "ninjas"               = "ninjas"
    "rc"                 = "rc"           
    "preprod"              = "preprod"
  }

  # Team Namespaces - expanded to match enabled repositories
  team_namespaces = {
    "bigdata"              = "bigdata"
    "e2e"                  = "e2e"
    "emarking-e2e"         = "emarking-e2e"
    "emarking-rc"        = "emarking-rc" 
    "eagles"               = "eagles"
    "jackals"              = "jackals"
    "octopus"              = "octopus"
    "pandas"               = "pandas"
    "panthers"             = "panthers"
    "sharks"               = "sharks"
    "stingrays"            = "stingrays"
    "storks"               = "storks"
    "turtles"              = "turtles"
    "unicorns"             = "unicorns"
    "ccl-e2e"              = "ccl-e2e"
    "ccl-jackals"          = "ccl-jackals"
    "ccl-unicorns"         = "ccl-unicorns"
    "ccl-rc"             = "ccl-rc"  
    "ccl-sharks"           = "ccl-sharks"
    "super-admin-jackals"  = "super-admin-jackals"
    "super-admin-rc"     = "super-admin-rc"
    "super-admin-e2e"      = "super-admin-e2e"
    "super-admin-sharks"   = "super-admin-sharks"
    "ninjas"               = "ninjas"
    "rc"                 = "rc"            
    "preprod"              = "preprod"
  }

  # Ensure namespaces are created by the FluxCD module
  namespaces = toset(keys({
    bigdata = true
    #e2e = false
    #emarking-e2e = true
    emarking-rc = true
    eagles = true
    jackals = true
    octopus = true
    pandas = true
    panthers = true
    sharks = true
    stingrays = true
    storks = true
    turtles = true
    unicorns = true
    #ccl-e2e = false
    ccl-jackals = true
    ccl-unicorns = true
    ccl-rc = true
    ccl-sharks = true
    super-admin-jackals = true
    super-admin-rc = true
    super-admin-e2e = true
    super-admin-sharks = true
    ninjas = true
    rc = true
    #preprod = true
  }))

  # Kustomization Configuration (AWS Style - Simplified)
  kustomization_config = {
    timeout = "5m"
    retry_interval = "30s"
    prune = true
    wait = false
    force = false
  }

  # Tags (use Kubernetes-compliant labels)
  tags = local.k8s_labels
}

# -------------------------------------------------------------------
# Root Module: Deploy Karpenter for Node Auto-provisioning
# -------------------------------------------------------------------
module "karpenter_plugin" {
  source = "../../../../module/azure/aks-plugins/karpenter"

  # Enable Karpenter
  enable_karpenter = true

  # AKS Configuration
  cluster_name                        = module.aks_cluster.cluster_name
  resource_group_name                 = data.azurerm_resource_group.nprd_rg.name
  location                           = data.azurerm_resource_group.nprd_rg.location
  aks_cluster_id                     = module.aks_cluster.cluster_id
  aks_cluster_identity_principal_id  = module.aks_cluster.identity[0].principal_id
  aks_cluster_kube_config_raw        = module.aks_cluster.kube_config
  aks_cluster_endpoint               = module.aks_cluster.cluster_endpoint
  aks_node_resource_group_name       = module.aks_cluster.node_resource_group

  # Network Configuration - Using data sources since AKS module doesn't output these
  vnet_id        = data.azurerm_virtual_network.nprd_vnet.id
  aks_subnet_id  = data.azurerm_subnet.nprd_aks_subnet.id
  vnet_subnet_id = data.azurerm_subnet.nprd_aks_subnet.id

  # NodePool Configuration
  nodepool_configs = {
    default = {
      name          = "default"
      description   = "General purpose NodePool for generic workloads"
      cpu_limit     = "50000"
      memory_limit  = "50000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D"]
      labels = {
        Name = "karpenter-default"
      }
    }
    nprde2espot = {
      name          = "nprde2espot"
      description   = "E2E testing NodePool with spot instances"
      cpu_limit     = "10000"
      memory_limit  = "10000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D", "E"]
      labels = {
        Name        = "karpenter-nprde2espot"
        Environment = "e2e"
        Workload    = "testing"
      }
    }
    nprdjackalsspot = {
      name          = "nprdjackalsspot"
      description   = "jackals testing NodePool with spot instances"
      cpu_limit     = "10000"
      memory_limit  = "10000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D", "E"]
      labels = {
        Name        = "karpenter-nprdjackalsspot"
        Environment = "jackals"
        Workload    = "testing"
        workload-type =  "jackals"
      }
    }
    nprdpreprodspot = {
      name          = "nprdpreprodspot"
      description   = "Preprod  NodePool with spot instances"
      cpu_limit     = "10000"
      memory_limit  = "10000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D", "E"]
      labels = {
        Name        = "karpenter-nprdpreprodspot"
        Environment = "preprod"
        Workload    = "testing"
        workload-type =  "preprod"
      }
    }
    nprdrcspot = {
      name          = "nprdrcspot"
      description   = "Resource constrained NodePool with spot instances"
      cpu_limit     = "20000"
      memory_limit  = "20000Gi"
      capacity_type = "spot"
      sku_cpu       = ["4", "8", "16"]
      sku_family    = ["F"]
      labels = {
        Name        = "karpenter-nprdrcspot"
        Environment = "resource-constrained"
        Workload    = "compute-intensive"
      }
    }
    nprdcclrcspot = {
      name          = "nprdcclrcspot"
      description   = "Compute cluster NodePool with spot instances"
      cpu_limit     = "30000"
      memory_limit  = "30000Gi"
      capacity_type = "spot"
      sku_cpu       = ["8", "16", "32"]
      sku_family    = ["NC"]
      labels = {
        Name        = "karpenter-nprdcclrcspot"
        Environment = "compute-cluster"
        Workload    = "high-performance"
      }
    }
    nprdccle2espot = {
      name          = "nprdccle2espot"
      description   = "Compute cluster E2E testing NodePool with spot instances"
      cpu_limit     = "15000"
      memory_limit  = "15000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D", "E"]
      labels = {
        Name        = "karpenter-nprdccle2espot"
        Environment = "compute-cluster-e2e"
        Workload    = "testing-high-performance"
      }
    }
  }

  # YAML File Configuration
  nodeclass_file = "${path.module}/plugins/karpenter-nodeclass.yaml"  # Custom AKSNodeClass file
  create_nodeclass = true  # Enable AKSNodeClass creation

  # AKS Cluster Dependency
  aks_cluster_dependency = module.aks_cluster

  # Tags (Azure-compatible, no dots or special characters)
  tags = local.tags
}
# -------------------------------------------------------------------
# Root Module: Deploy Node Exporter for Prometheus Monitoring
# -------------------------------------------------------------------
# module "node_exporter_plugin" {
#   source = "../../../../module/azure/aks-plugins/node-exporter"

#   # Installation Control
#   install_node_exporter = false

#   # AKS Configuration
#   cluster_name           = module.aks_cluster.cluster_name
#   resource_group_name    = data.azurerm_resource_group.nprd_rg.name
#   aks_cluster_dependency = module.aks_cluster

#   # Node Exporter Configuration
#   helm_release_name     = "node-exporter"
#   node_exporter_version = "4.44.0"
#   namespace             = "monitoring"
#   create_namespace      = true

#   # ServiceMonitor Configuration (enable if using Prometheus Operator)
#   enable_service_monitor = false  # Set to true if using kube-prometheus-stack
#   service_monitor_namespace = "monitoring"
#   service_monitor_interval = "15s"

#   # Use custom values from local YAML file in plugins directory
#   custom_values_file = "${path.module}/plugins/node-exporter-values.yaml"

#   # Tags
#   tags = local.k8s_labels
# }

# -------------------------------------------------------------------
# Root Module: Deploy Skooner Kubernetes Dashboard
# -------------------------------------------------------------------
module "skooner_plugin" {
  source = "../../../../module/azure/aks-plugins/skooner"

  # Enable / Disable Skooner
  enable_skooner = true

  # Helm Configuration
  skooner_release_name   = "skooner"
  skooner_helm_repo_name = "https://charts.christianhuth.de"
  skooner_version        = "0.1.0"
  skooner_values_file    = "${path.module}/plugins/skooner-values.yaml"

  # Namespace for Skooner
  namespace = "kube-system"

  # Helm Deployment Configuration
  create_namespace = false
  wait            = true
  timeout         = 300
  replace         = true
  force_update    = true

  # Azure-style Tags
  tags = {
    "Environment" = "non-prod"
    "Project"     = "AlefEducation"
    "ManagedBy"   = "terraform"
    "CreatedBy"   = "aks-module"
    "Purpose"     = "kubernetes-dashboard"
    "Component"   = "skooner"
    "Owner"       = "devops-team"
  }
}

# -------------------------------------------------------------------
# Root Module: Deploy External-Secrets Operator for Secret Management
# -------------------------------------------------------------------
module "external_secrets_plugin" {
  source = "../../../../module/azure/aks-plugins/external-secrets"

  # Installation Control
  install_external_secrets = true  # Set to true to enable

  # AKS Configuration
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.nprd_rg.name
  aks_cluster_dependency = module.aks_cluster

  # External-Secrets Configuration
  helm_release_name        = "external-secrets"
  external_secrets_version = "0.20.2"
  namespace                = "external-secrets"
  create_namespace         = true

  # Use custom values from local YAML file in plugins directory
  custom_values_file = "${path.module}/plugins/external-secrets-values.yaml"

  # Tags
  tags = local.k8s_labels
}

# -------------------------------------------------------------------
# Root Module: Deploy Kyverno Policy Engine for AKS
# -------------------------------------------------------------------
module "kyverno_plugin" {
  source = "../../../../module/azure/aks-plugins/kyverno"

  # Installation Control
  install_kyverno      = false  # Set to true to enable Kyverno
  install_policies     = false  # Set to true to install Kyverno policies
  enable_notation_azure = false # Set to true to enable Azure Notation for image verification

  # AKS Configuration
  cluster_name           = module.aks_cluster.cluster_name
  resource_group_name    = data.azurerm_resource_group.nprd_rg.name
  aks_cluster_dependency = module.aks_cluster

  # Kyverno Configuration
  namespace                      = "kyverno"
  namespace_create               = false  # Create namespace automatically
  kyverno_chart_version          = "3.1.4"
  kyverno_policies_chart_version = "3.1.4"

  # Custom Values Files (optional)
  custom_values_file          = "${path.module}/plugins/kyverno-values.yaml"  # Use custom values
  custom_policies_values_file = "${path.module}/plugins/kyverno-policies-values.yaml"  # Use custom policy values

  # Policy Configuration
  allowed_registries = [
    "mcr.microsoft.com",
    "docker.io",
    "ghcr.io",
    "quay.io"
  ]

  validationFailureAction = "Audit"  # Options: Audit or Enforce

  namespaces_ignored = [
    "kube-system",
    "kube-public",
    "kube-node-lease",
    "kyverno",
    "flux-system",
    "external-secrets"
  ]

  # Azure Specific Configuration
  acr_endpoint                      = ""  # Add your ACR endpoint if using ACR
  azure_workload_identity_client_id = ""  # Add if using Azure Notation
  azure_signer_id                   = ""  # Add if using Azure Notation

  # Tags
  tags = local.k8s_labels
}

# External DNS Plugin
module "external_dns_plugin" {
  source = "../../../../module/azure/aks-plugins/external-dns"

  # Installation Control
  install_external_dns = true  # Set to true to enable External DNS

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # External DNS Configuration
  external_dns_release_name = "external-dns"
  external_dns_repository   = "https://kubernetes-sigs.github.io/external-dns"
  external_dns_version      = "1.14.5"
  namespace                 = "kube-system"
  create_namespace          = false

  # Values File Configuration
  external_dns_values_file = "${path.module}/plugins/external-dns-values.yaml"

  # Deployment Configuration
  wait_for_deployment = false
  helm_timeout        = 300
  force_update        = true
  recreate_pods       = false

  # Tags
  tags = local.k8s_labels
}

# CNI Metrics Helper Plugin
# module "cni_metrics_helper_plugin" {
#   source = "../../../../module/azure/aks-plugins/cni-metrics-helper"

#   # Installation Control
#   install_cni_metrics_helper = true  # Set to true to enable CNI Metrics Helper

#   # AKS Configuration
#   aks_cluster_dependency = module.aks_cluster

#   # CNI Metrics Helper Configuration
#   cni_metrics_helper_release_name = "cni-metrics-helper"
#   cni_metrics_helper_repository   = ""  # Not used for custom deployment
#   cni_metrics_helper_version      = "1.0.0"
#   namespace                        = "kube-system"

#   # Values File Configuration
#   cni_metrics_helper_values_file = ""  # Not used for custom deployment

#   # Deployment Configuration
#   wait_for_deployment = false
#   helm_timeout        = 300
#   force_update        = true
#   recreate_pods       = false

#   # Tags
#   tags = local.k8s_labels
# }

# CloudZero Agent Plugin
module "cloudzero_agent_plugin" {
  source = "../../../../module/azure/aks-plugins/cloudzero"

  # Installation Control
  install_cloudzero_agent = true  # Set to true to enable CloudZero agent

  # AKS Configuration
  aks_cluster_dependency = module.aks_cluster

  # CloudZero Configuration
  cloudzero_release_name  = "cloudzero-agent"
  cloudzero_repository    = "https://cloudzero.github.io/cloudzero-charts"
  cloudzero_chart_version = "1.2.5"  # Specify version or leave empty for latest
  cloudzero_namespace     = "cloudzero"
  create_namespace        = true

  # CloudZero API Configuration
  cloudzero_api_key       = data.azurerm_key_vault_secret.cloudzero_api_key.value
  cluster_name            = module.aks_cluster.cluster_name
  azure_subscription_id   = data.azurerm_client_config.current.subscription_id
  azure_region            = module.aks_cluster.location

  # Docker Registry Secret Configuration
  create_docker_registry_secret = false  # Set to true if Docker registry pull secret is needed
  docker_registry_secret_name   = "dockerregistrypullsecret"
  docker_registry_config_json   = ""  # Set from Key Vault or environment variable

  # Values File Configuration
  cloudzero_values_file = "${path.module}/plugins/cloudzero-values.yaml"

  # Deployment Configuration
  wait_for_deployment = false
  helm_timeout        = 300
  force_update        = true
  replace             = true
  recreate_pods       = false

  # Tags
  tags = local.k8s_labels
}
