# Kyverno Module Outputs

output "kyverno_namespace" {
  description = "Kyverno namespace"
  value       = var.install_kyverno ? var.namespace : null
}

output "kyverno_helm_release_name" {
  description = "Kyverno Helm release name"
  value       = var.install_kyverno ? helm_release.kyverno[0].name : null
}

output "kyverno_helm_release_status" {
  description = "Kyverno Helm release status"
  value       = var.install_kyverno ? helm_release.kyverno[0].status : null
}

output "kyverno_policies_helm_release_name" {
  description = "Kyverno Policies Helm release name"
  value       = var.install_kyverno && var.install_policies ? helm_release.kyverno_policies[0].name : null
}
