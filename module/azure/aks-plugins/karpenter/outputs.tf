# AKS Karpenter Module Outputs

output "karpenter_enabled" {
  description = "Whether Karpenter is enabled"
  value       = var.enable_karpenter
}

# output "karpenter_nodepools_applied" {
#   description = "Whether Karpenter NodePools have been applied"
#   value       = var.enable_karpenter ? length(kubernetes_manifest.karpenter_nodepools) > 0 : false
# }

# output "karpenter_nodepool_count" {
#   description = "Number of Karpenter NodePools applied"
#   value       = var.enable_karpenter ? length(kubernetes_manifest.karpenter_nodepools) : 0
# }

# output "karpenter_nodepool_names" {
#   description = "Names of the applied Karpenter NodePools"
#   value       = var.enable_karpenter ? keys(kubernetes_manifest.karpenter_nodepools) : []
# }

output "karpenter_nodepool_configs" {
  description = "Configuration of the applied Karpenter NodePools"
  value       = var.enable_karpenter ? var.nodepool_configs : {}
}

# output "karpenter_nodeclass_applied" {
#   description = "Whether Karpenter AKSNodeClass has been applied"
#   value       = var.enable_karpenter && var.create_nodeclass ? length(kubernetes_manifest.karpenter_nodeclass) > 0 : false
# }

output "karpenter_nodeclass_file" {
  description = "Path to the AKSNodeClass YAML file"
  value       = var.enable_karpenter && var.create_nodeclass ? var.nodeclass_file : null
}