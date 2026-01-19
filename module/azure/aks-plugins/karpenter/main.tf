# AKS Karpenter (Node Auto-provisioning) Module
# Deploys Karpenter NodePools via kubectl_manifest for dynamic node provisioning in AKS

# Use NodePool configurations from variable

# Karpenter NodePool Management via kubectl_manifest using for_each
resource "kubectl_manifest" "karpenter_nodepools" {
  for_each = var.enable_karpenter ? var.nodepool_configs : {}
  
  server_side_apply = true
  
  yaml_body = yamlencode({
    apiVersion = "karpenter.sh/v1"
    kind       = "NodePool"
    metadata = {
      name = each.value.name
      annotations = {
        "kubernetes.io/description" = each.value.description
      }
    }
    spec = {
      disruption = {
        consolidateAfter      = "5m"
        consolidationPolicy   = "WhenEmptyOrUnderutilized"
      }
      limits = {
        cpu    = each.value.cpu_limit
        memory = each.value.memory_limit
      }
      template = {
        metadata = {
          labels = each.value.labels
        }
        spec = {
          nodeClassRef = {
            name  = "default"
            group = "karpenter.azure.com"
            kind  = "AKSNodeClass"
          }
          requirements = [
            {
              key      = "kubernetes.io/arch"
              operator = "In"
              values   = ["amd64"]
            },
            {
              key      = "kubernetes.io/os"
              operator = "In"
              values   = ["linux"]
            },
            {
              key      = "karpenter.sh/capacity-type"
              operator = "In"
              values   = [each.value.capacity_type]
            },
            {
              key      = "karpenter.azure.com/sku-cpu"
              operator = "In"
              values   = each.value.sku_cpu
            },
            {
              key      = "karpenter.azure.com/sku-family"
              operator = "In"
              values   = each.value.sku_family
            }
          ]
        }
      }
    }
  })

  depends_on = [
    var.aks_cluster_dependency
  ]
}

# Optional: Create AKSNodeClass if needed
resource "kubectl_manifest" "karpenter_nodeclass" {
  count = var.enable_karpenter && var.create_nodeclass ? 1 : 0
  
  server_side_apply = true
  
  # Dynamic AKSNodeClass configuration - use custom file if provided, otherwise use template
  yaml_body = var.nodeclass_file != "" ? file(var.nodeclass_file) : templatefile("${path.module}/aksnodeclass.tpl", {
    # Basic Configuration
    nodeclass_name = var.nodeclass_name
    image_family = var.image_family
    vnet_subnet_id = var.vnet_subnet_id
    os_disk_size_gb = var.os_disk_size_gb
    max_pods = var.max_pods
    
    # Tag Configuration
    environment = var.environment
    project = var.project
    managed_by = var.managed_by
    created_by = var.created_by
    purpose = var.purpose
    component = var.component
    owner = var.owner
    bia = var.bia
    data = var.data_tag
    build = var.build
    modified_by = var.modified_by
    crown_jewel = var.crown_jewel
    
    # Kubelet Configuration
    cpu_manager_policy = var.cpu_manager_policy
    cpu_cfs_quota = var.cpu_cfs_quota
    cpu_cfs_quota_period = var.cpu_cfs_quota_period
    image_gc_high_threshold_percent = var.image_gc_high_threshold_percent
    image_gc_low_threshold_percent = var.image_gc_low_threshold_percent
    topology_manager_policy = var.topology_manager_policy
    container_log_max_size = var.container_log_max_size
    container_log_max_files = var.container_log_max_files
    pod_pids_limit = var.pod_pids_limit
    allowed_unsafe_sysctls = var.allowed_unsafe_sysctls
  })

  depends_on = [
    var.aks_cluster_dependency
  ]
}
