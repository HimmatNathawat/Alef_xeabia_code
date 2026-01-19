apiVersion: karpenter.azure.com/v1beta1
kind: AKSNodeClass
metadata:
  name: ${nodeclass_name}
spec:
  # Image family configuration - Ubuntu 22.04 LTS
  imageFamily: ${image_family}

  # Virtual network subnet configuration
  vnetSubnetID: ${vnet_subnet_id}

  # OS disk size configuration - 128 GB (good for most workloads)
  osDiskSizeGB: ${os_disk_size_gb}

  # Maximum pods per node configuration
  # For Azure CNI with overlay networking (your setup)
  maxPods: ${max_pods}

  # Azure resource tags for your environment
  tags:
    Environment: ${environment}
    Project: ${project}
    ManagedBy: ${managed_by}
    Created: ${created_by}
    Purpose: ${purpose}
    Component: ${component}
    Owner: ${owner}
    BIA: ${bia}
    Data: ${data_tag}
    CrownJewel : ${crown_jewel}
    ModifiedBy : ${modified_by}
    Build     : $ {build}

  # Kubelet configuration optimized for your setup
  kubelet:
    # CPU management policy for better performance
    cpuManagerPolicy: ${cpu_manager_policy}

    # CPU CFS quota enforcement
    cpuCFSQuota: ${cpu_cfs_quota}
    cpuCFSQuotaPeriod: ${cpu_cfs_quota_period}

    # Image garbage collection thresholds
    imageGCHighThresholdPercent: ${image_gc_high_threshold_percent}
    imageGCLowThresholdPercent: ${image_gc_low_threshold_percent}

    # Topology manager policy for NUMA awareness
    topologyManagerPolicy: ${topology_manager_policy}

    # Container log configuration
    containerLogMaxSize: ${container_log_max_size}
    containerLogMaxFiles: ${container_log_max_files}

    # Pod process limits
    podPidsLimit: ${pod_pids_limit}

    # Allowed unsafe sysctls for networking
    allowedUnsafeSysctls: ${allowed_unsafe_sysctls}
