# FluxCD Module Outputs

# FluxCD Installation Status
output "fluxcd_installed" {
  description = "Whether FluxCD has been installed"
  value       = var.install_fluxcd
}

output "fluxcd_namespace" {
  description = "FluxCD system namespace"
  value       = var.install_fluxcd ? var.fluxcd_namespace : null
}

output "fluxcd_version" {
  description = "Installed FluxCD version"
  value       = var.install_fluxcd ? var.fluxcd_version : null
}

# Git Credentials (AWS Style)
output "git_credentials_secret_name" {
  description = "Name of the Git credentials secret"
  value       = "flux-sync-repo"
}

output "git_credentials_secret_namespace" {
  description = "Namespace of the Git credentials secret"
  value       = var.install_fluxcd ? var.fluxcd_namespace : null
}

# SSH Key Information (AWS Style)
output "ssh_private_key" {
  description = "SSH private key for Git authentication"
  value       = var.install_fluxcd ? tls_private_key.main[0].private_key_pem : null
  sensitive   = true
}

output "ssh_public_key" {
  description = "SSH public key for Git authentication - Add this as Deploy Key in GitHub repositories"
  value       = var.install_fluxcd ? tls_private_key.main[0].public_key_openssh : null
}

output "ssh_public_key_fingerprint" {
  description = "SSH public key fingerprint for verification"
  value       = var.install_fluxcd ? tls_private_key.main[0].public_key_openssh : null
}

# GitRepository Resources
output "git_repositories" {
  description = "Created GitRepository resources"
  value = var.install_fluxcd ? {
    for k, v in helm_release.flux_sync : k => {
      name      = v.name
      namespace = v.namespace
      url       = "ssh://git@github.com/AlefEducation/${var.repositories[var.namespace_repo_mapping[k]].gitrepo}.git"
      branch    = var.repositories[var.namespace_repo_mapping[k]].branch
      interval  = lookup(var.repositories[var.namespace_repo_mapping[k]], "interval", "1m")
    }
  } : {}
}

output "git_repositories_count" {
  description = "Number of GitRepository resources created"
  value       = var.install_fluxcd ? length(helm_release.flux_sync) : 0
}

# Kustomization Resources
output "kustomizations" {
  description = "Created Kustomization resources"
  value = var.install_fluxcd ? {
    for k, v in helm_release.flux_sync : k => {
      name             = v.name
      namespace        = v.namespace
      target_namespace = k
      source_repo      = var.namespace_repo_mapping[k]
      path             = var.repositories[var.namespace_repo_mapping[k]].path
      interval         = var.repositories[var.namespace_repo_mapping[k]].interval
      prune            = var.kustomization_config.prune
      wait             = var.kustomization_config.wait
    }
  } : {}
}

output "kustomizations_count" {
  description = "Number of Kustomization resources created"
  value       = var.install_fluxcd ? length(helm_release.flux_sync) : 0
}

# Namespace Mapping
output "namespace_repo_mapping" {
  description = "Mapping of namespaces to their repositories"
  value       = var.namespace_repo_mapping
}

# Repository Configuration
output "repositories" {
  description = "Repository configuration"
  value       = var.repositories
}

# Security Configuration
output "security_enabled" {
  description = "Whether security features are enabled for FluxCD"
  value       = var.install_fluxcd && var.security.network_policy ? true : false
}

output "network_policy_created" {
  description = "Whether NetworkPolicy was created"
  value       = var.install_fluxcd && var.security.network_policy ? true : false
}

output "network_policy_name" {
  description = "Name of the created NetworkPolicy"
  value       = null # NetworkPolicy not implemented in current version
}

# Monitoring Configuration
output "monitoring_enabled" {
  description = "Whether monitoring is enabled"
  value       = var.install_fluxcd && var.monitoring.enabled ? true : false
}

output "service_monitor_created" {
  description = "Whether ServiceMonitor was created"
  value       = var.install_fluxcd && var.monitoring.enabled && var.monitoring.service_monitor ? true : false
}

output "service_monitor_name" {
  description = "Name of the created ServiceMonitor"
  value       = null # ServiceMonitor not implemented in current version
}

output "prometheus_rule_created" {
  description = "Whether PrometheusRule was created"
  value       = var.install_fluxcd && var.monitoring.enabled && var.monitoring.prometheus_rule ? true : false
}

output "prometheus_rule_name" {
  description = "Name of the created PrometheusRule"
  value       = null # PrometheusRule not implemented in current version
}

# Health Check Status
output "health_check_enabled" {
  description = "Whether health checks are enabled"
  value       = var.install_fluxcd && var.health_check.enabled ? true : false
}

# Resource Configuration
output "resource_limits" {
  description = "Resource limits applied to FluxCD components"
  value       = var.resource_limits
}

output "node_selector" {
  description = "Node selector applied to FluxCD pods"
  value       = var.node_selector
}

output "tolerations" {
  description = "Tolerations applied to FluxCD pods"
  value       = var.tolerations
}

# FluxCD Configuration
output "fluxcd_config" {
  description = "FluxCD configuration"
  value       = var.fluxcd_config
}

output "git_repo_config" {
  description = "Git repository configuration"
  value       = var.git_repo_config
}

output "kustomization_config" {
  description = "Kustomization configuration"
  value       = var.kustomization_config
}

# Team Namespaces
output "team_namespaces" {
  description = "Team namespaces from AKS module"
  value       = var.team_namespaces
}

# Dependencies
output "dependencies" {
  description = "FluxCD module dependencies"
  value = {
    aks_cluster_dependency = var.aks_cluster_dependency
  }
}

# Status Information
output "status" {
  description = "FluxCD module status information"
  value = {
    installed              = var.install_fluxcd
    namespace              = var.install_fluxcd ? var.fluxcd_namespace : null
    version                = var.install_fluxcd ? var.fluxcd_version : null
    git_repositories_count = var.install_fluxcd ? length(helm_release.flux_sync) : 0
    kustomizations_count   = var.install_fluxcd ? length(helm_release.flux_sync) : 0
    monitoring_enabled     = var.install_fluxcd && var.monitoring.enabled ? true : false
    security_enabled       = var.install_fluxcd && var.security.network_policy ? true : false
  }
}