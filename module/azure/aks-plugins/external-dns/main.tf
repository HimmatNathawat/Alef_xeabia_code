# External DNS Module for Azure AKS
# Deploys External DNS using Helm for automatic DNS record management

# Data source for current Azure client configuration (for subscription_id and tenant_id fallback)
data "azurerm_client_config" "current" {
}

# Azure User Assigned Managed Identity for External DNS
# Creates a new managed identity if create_workload_identity is true
# Reference: https://github.com/kubernetes-sigs/external-dns/blob/external-dns-helm-chart-1.14.5/docs/tutorials/azure.md#managed-identity-using-workload-identity
resource "azurerm_user_assigned_identity" "external_dns" {
  count = var.create_workload_identity ? 1 : 0

  name                = var.workload_identity_name != "" ? var.workload_identity_name : "${var.external_dns_release_name}-identity"
  resource_group_name = local.azure_resource_group_name
  location            = var.azure_resource_group_location

  tags = merge(var.tags, {
  "Created" = formatdate("YYYY-MM-DD", timestamp()) })

  lifecycle {
    ignore_changes = [tags["Created"]]
  }
}

# Role Assignment: DNS Zone Contributor
# Grants the managed identity permission to create/update/delete DNS records
resource "azurerm_role_assignment" "dns_zone_contributor" {
  count = var.create_workload_identity  && var.azure_dns_zone_id != "" ? 1 : 0

  scope                = var.azure_dns_zone_id
  role_definition_name = "DNS Zone Contributor"
  principal_id         = azurerm_user_assigned_identity.external_dns[0].principal_id

  depends_on = [azurerm_user_assigned_identity.external_dns]
}

# Role Assignment: Reader on Resource Group
# Grants the managed identity permission to read the resource group (required by External DNS)
resource "azurerm_role_assignment" "resource_group_reader" {
  count = var.create_workload_identity && var.assign_resource_group_reader_role ? 1 : 0

  scope                = var.azure_resource_group_id
  role_definition_name = "Reader"
  principal_id         = azurerm_user_assigned_identity.external_dns[0].principal_id

  depends_on = [azurerm_user_assigned_identity.external_dns]
}

# Federated Identity Credential
# Links the managed identity to the Kubernetes service account for workload identity
# Reference: https://learn.microsoft.com/en-us/azure/aks/workload-identity-deploy-cluster#establish-federated-identity-credential
resource "azurerm_federated_identity_credential" "external_dns" {
  count = var.create_workload_identity && var.use_workload_identity && var.aks_oidc_issuer_url != "" ? 1 : 0

  name                = "${var.external_dns_release_name}-federated-credential"
  resource_group_name = local.azure_resource_group_name
  parent_id           = azurerm_user_assigned_identity.external_dns[0].id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = var.aks_oidc_issuer_url
  subject             = "system:serviceaccount:${var.namespace}:${var.service_account_name}"

  depends_on = [azurerm_user_assigned_identity.external_dns]
}

# Extended local values for Azure configuration
# Uses values from created managed identity when available, otherwise falls back to variables or client config
locals {
  # Extract resource group name from resource group ID
  # Azure resource group ID format: /subscriptions/{subscription-id}/resourceGroups/{resource-group-name}
  azure_resource_group_name = var.azure_resource_group_id != "" ? try(split("/", var.azure_resource_group_id)[4], "") : ""

  # Workload identity client ID
  workload_identity_client_id = try(
    azurerm_user_assigned_identity.external_dns[0].client_id,
    var.azure_workload_identity_client_id,
    ""
  )

  # Tenant ID: Use from managed identity if created, otherwise use variable, or fallback to client config
  azure_tenant_id = coalesce(
    try(azurerm_user_assigned_identity.external_dns[0].tenant_id, null),
    var.azure_tenant_id != "" ? var.azure_tenant_id : null,
    try(data.azurerm_client_config.current.tenant_id, null),
    ""
  )

  # Subscription ID: Extract from resource group ID if provided, otherwise use variable, or fallback to client config
  azure_subscription_id = coalesce(
    var.azure_resource_group_id != "" ? try(split("/", var.azure_resource_group_id)[2], null) : null,
    var.azure_subscription_id != "" ? var.azure_subscription_id : null,
    try(data.azurerm_client_config.current.subscription_id, null),
    ""
  )

  # Azure provider configuration flags
  needs_azure_config    = var.create_azure_config_configmap
  has_workload_identity = var.use_workload_identity && local.workload_identity_client_id != ""

  # Reusable Azure config volume mounts (used in both custom values override and template)
  # Reference ConfigMap to create implicit dependency (ensures ConfigMap is created before Helm release)
  _configmap_exists = try(length(kubernetes_config_map.azure_config) > 0, false)


  azure_config_volumes = local.needs_azure_config ? [
    {
      name = "azure-config"
      configMap = {
        name = "azure-config"
      }
    }
  ] : []

  azure_config_volume_mounts = local.needs_azure_config ? [
    {
      name      = "azure-config"
      mountPath = "/etc/kubernetes"
      readOnly  = true
    }
  ] : []

  azure_config_env = local.needs_azure_config ? concat(
    [
      {
        name  = "AZURE_CONFIG_FILE"
        value = "/etc/kubernetes/azure.json"
      }
    ],
    local.has_workload_identity ? [] : [
      {
        name  = "AZURE_USE_MANAGED_IDENTITY_EXTENSION"
        value = var.azure_use_managed_identity ? "true" : "false"
      }
    ]
  ) : []


}

# Azure Config ConfigMap
# ConfigMap is REQUIRED for Azure provider (both Workload Identity and Managed Identity methods)
# Contains azure.json with tenantId, subscriptionId, resourceGroup, and authentication method flags
# Reference: https://github.com/kubernetes-sigs/external-dns/blob/external-dns-helm-chart-1.14.5/docs/tutorials/azure.md
resource "kubernetes_config_map" "azure_config" {
  count = local.needs_azure_config ? 1 : 0

  metadata {
    name      = "azure-config"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name"       = "external-dns"
      "app.kubernetes.io/component"  = "azure-config"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  data = {
    "azure.json" = jsonencode({
      cloud          = "AzurePublicCloud"
      tenantId       = local.azure_tenant_id
      subscriptionId = var.dns_zone_azure_subscription_id
      resourceGroup  = var.dns_zone_azure_resource_group
      # When using Workload Identity, set useWorkloadIdentityExtension to true
      # and useManagedIdentityExtension should be false
      useWorkloadIdentityExtension = var.use_workload_identity ? true : false
      useManagedIdentityExtension  = var.use_workload_identity ? false : var.azure_use_managed_identity
      # userAssignedIdentityID is only needed for AAD Pod Identity, not Workload Identity
      userAssignedIdentityID = var.use_workload_identity ? null : (var.azure_managed_identity_client_id != "" ? var.azure_managed_identity_client_id : null)
    })
  }

  depends_on = [
    var.aks_cluster_dependency
  ]
}

# External DNS Helm Release
resource "helm_release" "external_dns" {

  name       = var.external_dns_release_name
  repository = var.external_dns_repository
  chart      = "external-dns"
  version    = var.external_dns_version
  namespace  = var.namespace

  # Values file - use custom file if provided, otherwise use template
  # Azure-specific overrides (service account, pod labels, volumes) are included via defaults.tpl
  values = concat(
    var.external_dns_values_file != "" ? [file(var.external_dns_values_file)] : [
      templatefile("${path.module}/external-dns-values.tpl", {
        # Azure Configuration
        provider                         = var.dns_provider

        # Domain Configuration
        domain_filters = var.domain_filters
        txt_owner_id   = var.txt_owner_id
        sources        = var.sources
        policy         = var.policy

        # Logging Configuration
        log_level  = var.log_level
        log_format = var.log_format

        # Resource Configuration
        cpu_limit      = var.cpu_limit
        memory_limit   = var.memory_limit
        cpu_request    = var.cpu_request
        memory_request = var.memory_request
        replica_count  = var.replica_count

        # Service Account Configuration
        # When workload identity is enabled, create ServiceAccount with workload identity annotation
        service_account_create = var.service_account_create
        service_account_name   = var.service_account_name
        service_account_annotations = jsonencode(merge(
          var.service_account_annotations,
          var.use_workload_identity && local.workload_identity_client_id != "" ? {
            "azure.workload.identity/client-id" = local.workload_identity_client_id
          } : {}
        ))

        # Security Configuration
        security_context_run_as_non_root     = var.security_context_run_as_non_root
        security_context_run_as_user         = var.security_context_run_as_user
        security_context_fs_group            = var.security_context_fs_group
        pod_security_context_run_as_non_root = var.pod_security_context_run_as_non_root
        pod_security_context_run_as_user     = var.pod_security_context_run_as_user
        pod_security_context_fs_group        = var.pod_security_context_fs_group

        # Scheduling Configuration
        node_selector = var.node_selector
        tolerations   = var.tolerations
        affinity      = var.affinity

        # Pod Configuration
        pod_annotations = var.pod_annotations
        pod_labels = merge(
          var.pod_labels,
          var.use_workload_identity ? {
            "azure.workload.identity/use" = "true"
          } : {}
        )

        # Service Configuration
        service_type = var.service_type
        service_port = var.service_port

        # RBAC Configuration
        rbac_create      = var.rbac_create
        rbac_api_version = var.rbac_api_version

        # Monitoring Configuration
        service_monitor_enabled        = var.service_monitor_enabled
        service_monitor_labels         = var.service_monitor_labels
        service_monitor_interval       = var.service_monitor_interval
        service_monitor_scrape_timeout = var.service_monitor_scrape_timeout

        # Additional Configuration
        extra_args = var.extra_args
        env_vars   = var.env_vars

        # Pod Disruption Budget
        pdb_enabled         = var.pdb_enabled
        pdb_min_available   = var.pdb_min_available
        pdb_max_unavailable = var.pdb_max_unavailable

        # Network Policy
        network_policy_enabled = var.network_policy_enabled
        network_policy_ingress = var.network_policy_ingress
        network_policy_egress  = var.network_policy_egress

        # Health Check Configuration
        health_check_enabled           = var.health_check_enabled
        health_check_initial_delay     = var.health_check_initial_delay
        health_check_period            = var.health_check_period
        health_check_timeout           = var.health_check_timeout
        health_check_failure_threshold = var.health_check_failure_threshold
        health_check_success_threshold = var.health_check_success_threshold

        # Metrics Configuration
        metrics_enabled             = var.metrics_enabled
        metrics_port                = var.metrics_port
        metrics_path                = var.metrics_path
        metrics_service_enabled     = var.metrics_service_enabled
        metrics_service_type        = var.metrics_service_type
        metrics_service_port        = var.metrics_service_port
        metrics_service_annotations = var.metrics_service_annotations

        # Image Configuration
        image_repository   = var.image_repository
        image_tag          = var.image_tag
        image_pull_policy  = var.image_pull_policy
        image_pull_secrets = var.image_pull_secrets

        # Namespace Configuration
        namespace             = var.namespace
        namespace_create      = var.namespace_create
        namespace_labels      = var.namespace_labels
        namespace_annotations = var.namespace_annotations

        # Helm Configuration
        external_dns_release_name = var.external_dns_release_name
        external_dns_version      = var.external_dns_version
        external_dns_repository   = var.external_dns_repository
        helm_timeout              = var.helm_timeout
        wait_for_deployment       = var.wait_for_deployment
        force_update              = var.force_update
        recreate_pods             = var.recreate_pods

        # Azure DNS Configuration
        azure_dns_enabled                    = var.azure_dns_enabled
        azure_resource_group             = local.azure_resource_group_name
        azure_dns_subscription_id            = var.azure_dns_subscription_id
        azure_dns_tenant_id                  = var.azure_dns_tenant_id
        azure_dns_use_managed_identity       = var.azure_dns_use_managed_identity
        azure_dns_managed_identity_client_id = var.azure_dns_managed_identity_client_id

        # DNS Provider Configuration
        dns_provider_name   = var.dns_provider_name
        dns_provider_config = var.dns_provider_config

        # Sync Configuration
        sync_enabled  = var.sync_enabled
        sync_interval = var.sync_interval
        sync_timeout  = var.sync_timeout

        # Debug Configuration
        dry_run         = var.dry_run
        debug_enabled   = var.debug_enabled
        verbose_enabled = var.verbose_enabled

        # Registry Configuration
        registry_txt_prefix = var.registry_txt_prefix
        registry_txt_suffix = var.registry_txt_suffix
        registry_owner_id   = var.registry_owner_id

        # Filter Configuration
        annotation_filters = var.annotation_filters
        label_filters      = var.label_filters
        zone_filters       = var.zone_filters
        exclude_domains    = var.exclude_domains
        include_domains    = var.include_domains

        # FQDN Configuration
        fqdn_template              = var.fqdn_template
        combine_fqdn_annotation    = var.combine_fqdn_annotation
        ignore_hostname_annotation = var.ignore_hostname_annotation
        ignore_ingress_tls_secret  = var.ignore_ingress_tls_secret

        # Compatibility Configuration
        compatibility_kops    = var.compatibility_kops
        compatibility_istio   = var.compatibility_istio
        compatibility_knative = var.compatibility_knative
        compatibility_kong    = var.compatibility_kong
        compatibility_traefik = var.compatibility_traefik
      })
    ],
    # Always add Azure-specific defaults (service account, pod labels, volumes)
    [
      templatefile("${path.module}/defaults.tpl", {
        has_workload_identity       = local.has_workload_identity
        service_account_name        = var.service_account_name
        workload_identity_client_id = local.workload_identity_client_id
        service_account_annotations = var.service_account_annotations
        pod_labels                  = var.pod_labels
        has_azure_config            = length(local.azure_config_volumes) > 0 && local._configmap_exists
        azure_config_volumes        = local.azure_config_volumes
        azure_config_volume_mounts  = local.azure_config_volume_mounts
        azure_config_env            = local.azure_config_env
      })
    ]
  )

  create_namespace = var.create_namespace
  wait             = var.wait_for_deployment
  timeout          = var.helm_timeout
  force_update     = var.force_update
  recreate_pods    = var.recreate_pods

  depends_on = [var.aks_cluster_dependency,
    kubernetes_config_map.azure_config[0],
    azurerm_role_assignment.dns_zone_contributor[0],
    azurerm_role_assignment.resource_group_reader[0],
    azurerm_federated_identity_credential.external_dns[0]
  ]
}
