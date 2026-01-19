# Kyverno Module
# Deploys Kyverno policy engine for Kubernetes

# Kyverno Helm Release
resource "helm_release" "kyverno" {
  count = var.install_kyverno ? 1 : 0

  name       = "kyverno"
  repository = "https://kyverno.github.io/kyverno/"
  chart      = "kyverno"
  version    = var.kyverno_chart_version

  namespace        = var.namespace
  create_namespace = var.namespace_create
  
  # Use custom values file if provided
  values = var.custom_values_file != "" ? [
      file(var.custom_values_file)
  ] : []

  depends_on = [
    var.aks_cluster_dependency
  ]
}

# Ensure Azure Notation namespace via YAML when enabled
resource "kubectl_manifest" "notation_namespace" {
  count = var.enable_notation_azure && var.azure_notation_namespace != "" ? 1 : 0

  yaml_body = <<-YAML
apiVersion: v1
kind: Namespace
metadata:
  name: ${var.azure_notation_namespace}
YAML
}

# Install CRDs for Notation (TrustPolicy, TrustStore) via YAML before creating CRs
resource "kubectl_manifest" "notation_trustpolicies_crd" {
  count = var.enable_notation_azure ? 1 : 0

  yaml_body = file("${path.module}/crds/notation.nirmata.io_trustpolicies.yaml")

  depends_on = [kubectl_manifest.notation_namespace]
}

resource "kubectl_manifest" "notation_truststores_crd" {
  count = var.enable_notation_azure ? 1 : 0

  yaml_body = file("${path.module}/crds/notation.nirmata.io_truststores.yaml")

  depends_on = [kubectl_manifest.notation_namespace]
}

# TLS secret for Azure Notation service (optional)
resource "kubectl_manifest" "azure_notation_tls_pair_secret" {
  count = var.enable_notation_azure && var.create_azure_notation_tls_secret ? 1 : 0

  yaml_body = <<-YAML
apiVersion: v1
kind: Secret
metadata:
  name: ${var.azure_notation_service_name}.${var.azure_notation_namespace}.svc.tls-pair
  namespace: ${var.azure_notation_namespace}
type: kubernetes.io/tls
data:
  tls.crt: ${var.azure_notation_tls_cert}
  tls.key: ${var.azure_notation_tls_key}
YAML

  depends_on = [kubectl_manifest.notation_namespace]
}

resource "kubectl_manifest" "azure_notation_tls_ca_secret" {
  count = var.enable_notation_azure && var.create_azure_notation_tls_secret ? 1 : 0

  yaml_body = <<-YAML
apiVersion: v1
kind: Secret
metadata:
  name: ${var.azure_notation_service_name}.${var.azure_notation_namespace}.svc.tls-ca
  namespace: ${var.azure_notation_namespace}
type: Opaque
data:
  tls.crt: ${var.azure_notation_tls_ca_cert != "" ? var.azure_notation_tls_ca_cert : var.azure_notation_tls_cert}
YAML

  depends_on = [kubectl_manifest.notation_namespace]
}

# Kyverno Policies Helm Release
resource "helm_release" "kyverno_policies" {
  count = var.install_policies ? 1 : 0

  name       = "kyverno-policies"
  repository = "https://kyverno.github.io/kyverno/"
  chart      = "kyverno-policies"
  version    = var.kyverno_policies_chart_version
  namespace  = var.namespace
  create_namespace = var.namespace_create
  
  # Dynamic values configuration - prioritize YAML files, fallback to template files
  values = var.custom_policies_values_file != "" ? (
    endswith(var.custom_policies_values_file, ".yaml") || endswith(var.custom_policies_values_file, ".yml") ? [
      file(var.custom_policies_values_file)
    ] : [
      templatefile(var.custom_policies_values_file, {
        # Policy Configuration
        pod_security_standard = "restricted"
        allowed_base_images = var.allowed_registries
        azure_notation_image_verification = var.enable_notation_azure
        resource_limits = true
        security_context = true
        image_pull_policy = "IfNotPresent"
      })
    ]
  ) : [
    templatefile("${path.module}/kyverno-policies-values.tpl", {
      # Policy Configuration
      pod_security_standard = "restricted"
      allowed_base_images = var.allowed_registries
      azure_notation_image_verification = var.enable_notation_azure
      resource_limits = true
      security_context = true
      image_pull_policy = "IfNotPresent"
    })
  ]

  depends_on = [helm_release.kyverno]
}

# Azure Notation Service Account
resource "kubectl_manifest" "kyverno_azure_notation_sa" {
  count = var.enable_notation_azure ? 1 : 0

  yaml_body = var.custom_azure_notation_sa_file != "" ? (
    # For .yaml/.yml files, use file() directly (no template processing)
    # For .tpl files, use templatefile() with variables
    endswith(var.custom_azure_notation_sa_file, ".yaml") || endswith(var.custom_azure_notation_sa_file, ".yml") ? 
      file(var.custom_azure_notation_sa_file) : 
      templatefile(var.custom_azure_notation_sa_file, {
        azure_notation_service_account_name = var.azure_notation_sa_name
        azure_notation_namespace            = var.azure_notation_sa_namespace
        azure_client_id                     = var.azure_notation_sa_client_id
        azure_workload_identity_use         = var.azure_notation_sa_workload_identity_use
      })
  ) : templatefile("${path.module}/kyverno-azure-notation-sa.tpl", {
    azure_notation_service_account_name = var.azure_notation_sa_name
    azure_notation_namespace            = var.azure_notation_sa_namespace
    azure_client_id                     = var.azure_notation_sa_client_id
    azure_workload_identity_use         = var.azure_notation_sa_workload_identity_use
  })

  depends_on = [
    helm_release.kyverno,
    kubectl_manifest.notation_namespace
  ]
}

# Azure Notation Main
resource "kubectl_manifest" "kyverno_azure_notation" {
  count = var.enable_notation_azure ? 1 : 0

  yaml_body = var.custom_azure_notation_file != "" ? (
    endswith(var.custom_azure_notation_file, ".yaml") || endswith(var.custom_azure_notation_file, ".yml") ? 
      file(var.custom_azure_notation_file) : 
      templatefile(var.custom_azure_notation_file, {
        azure_notation_cluster_role_name = var.azure_notation_cluster_role_name
        azure_notation_cluster_role_binding_name = var.azure_notation_cluster_role_binding_name
        azure_notation_token_review_cluster_role_binding_name = var.azure_notation_token_review_cluster_role_binding_name
        azure_notation_role_name = var.azure_notation_role_name
        azure_notation_role_binding_name = var.azure_notation_role_binding_name
        azure_notation_deployment_name = var.azure_notation_deployment_name
        azure_notation_service_name  = var.azure_notation_service_name
        azure_notation_configmap_name = var.azure_notation_configmap_name
        azure_notation_configmap_debug   = var.azure_notation_configmap_debug
        # Additional required keys for template
        azure_notation_namespace                  = var.azure_notation_namespace
        azure_notation_cache_max_size             = var.azure_notation_cache_max_size
        azure_notation_cache_ttl_duration_seconds = var.azure_notation_cache_ttl_duration_seconds
        azure_notation_progress_deadline_seconds  = var.azure_notation_progress_deadline_seconds
        azure_notation_replicas                   = var.azure_notation_replicas
        azure_notation_revision_history_limit     = var.azure_notation_revision_history_limit
        azure_notation_rolling_update_max_surge   = var.azure_notation_rolling_update_max_surge
        azure_notation_rolling_update_max_unavailable = var.azure_notation_rolling_update_max_unavailable
        azure_notation_termination_grace_period_seconds = var.azure_notation_termination_grace_period_seconds
        azure_notation_security_context_run_as_non_root = var.azure_notation_security_context_run_as_non_root
        azure_notation_image                      = var.azure_notation_image
        azure_notation_image_pull_policy          = var.azure_notation_image_pull_policy
        azure_notation_memory_limit               = var.azure_notation_memory_limit
        azure_notation_memory_request             = var.azure_notation_memory_request
        azure_notation_cpu_request                = var.azure_notation_cpu_request
        azure_notation_health_port                = var.azure_notation_health_port
        azure_notation_liveness_probe_initial_delay_seconds = var.azure_notation_liveness_probe_initial_delay_seconds
        azure_notation_liveness_probe_period_seconds       = var.azure_notation_liveness_probe_period_seconds
        azure_notation_liveness_probe_timeout_seconds      = var.azure_notation_liveness_probe_timeout_seconds
        azure_notation_liveness_probe_success_threshold    = var.azure_notation_liveness_probe_success_threshold
        azure_notation_liveness_probe_failure_threshold    = var.azure_notation_liveness_probe_failure_threshold
        azure_notation_readiness_probe_initial_delay_seconds = var.azure_notation_readiness_probe_initial_delay_seconds
        azure_notation_readiness_probe_period_seconds       = var.azure_notation_readiness_probe_period_seconds
        azure_notation_readiness_probe_timeout_seconds      = var.azure_notation_readiness_probe_timeout_seconds
        azure_notation_readiness_probe_success_threshold    = var.azure_notation_readiness_probe_success_threshold
        azure_notation_readiness_probe_failure_threshold    = var.azure_notation_readiness_probe_failure_threshold
        azure_notation_security_context_run_as_user         = var.azure_notation_security_context_run_as_user
        azure_notation_security_context_run_as_group        = var.azure_notation_security_context_run_as_group
        azure_notation_security_context_allow_privilege_escalation = var.azure_notation_security_context_allow_privilege_escalation
        azure_notation_security_context_read_only_root_filesystem  = var.azure_notation_security_context_read_only_root_filesystem
        azure_notation_dir                          = var.azure_notation_dir
        azure_notation_default_trust_policy         = var.azure_notation_default_trust_policy
        azure_notation_mount_path                   = var.azure_notation_mount_path
        azure_notation_aws_region                   = var.azure_notation_aws_region
        azure_notation_service_port                 = var.azure_notation_service_port
        azure_notation_service_target_port          = var.azure_notation_service_target_port
        azure_notation_service_account_name         = var.azure_notation_service_account_name
      })
  ) : templatefile("${path.module}/kyverno-azure-notation.tpl", {
    azure_notation_cluster_role_name = var.azure_notation_cluster_role_name
    azure_notation_cluster_role_binding_name = var.azure_notation_cluster_role_binding_name
    azure_notation_token_review_cluster_role_binding_name = var.azure_notation_token_review_cluster_role_binding_name
    azure_notation_role_name = var.azure_notation_role_name
    azure_notation_role_binding_name = var.azure_notation_role_binding_name
    azure_notation_deployment_name = var.azure_notation_deployment_name
    azure_notation_service_name  = var.azure_notation_service_name
    azure_notation_configmap_name = var.azure_notation_configmap_name
    azure_notation_configmap_debug   = var.azure_notation_configmap_debug
    # Additional required keys for template
    azure_notation_namespace                  = var.azure_notation_namespace
    azure_notation_cache_max_size             = var.azure_notation_cache_max_size
    azure_notation_cache_ttl_duration_seconds = var.azure_notation_cache_ttl_duration_seconds
    azure_notation_progress_deadline_seconds  = var.azure_notation_progress_deadline_seconds
    azure_notation_replicas                   = var.azure_notation_replicas
    azure_notation_revision_history_limit     = var.azure_notation_revision_history_limit
    azure_notation_rolling_update_max_surge   = var.azure_notation_rolling_update_max_surge
    azure_notation_rolling_update_max_unavailable = var.azure_notation_rolling_update_max_unavailable
    azure_notation_termination_grace_period_seconds = var.azure_notation_termination_grace_period_seconds
    azure_notation_security_context_run_as_non_root = var.azure_notation_security_context_run_as_non_root
    azure_notation_image                      = var.azure_notation_image
    azure_notation_image_pull_policy          = var.azure_notation_image_pull_policy
    azure_notation_memory_limit               = var.azure_notation_memory_limit
    azure_notation_memory_request             = var.azure_notation_memory_request
    azure_notation_cpu_request                = var.azure_notation_cpu_request
    azure_notation_health_port                = var.azure_notation_health_port
    azure_notation_liveness_probe_initial_delay_seconds = var.azure_notation_liveness_probe_initial_delay_seconds
    azure_notation_liveness_probe_period_seconds       = var.azure_notation_liveness_probe_period_seconds
    azure_notation_liveness_probe_timeout_seconds      = var.azure_notation_liveness_probe_timeout_seconds
    azure_notation_liveness_probe_success_threshold    = var.azure_notation_liveness_probe_success_threshold
    azure_notation_liveness_probe_failure_threshold    = var.azure_notation_liveness_probe_failure_threshold
    azure_notation_readiness_probe_initial_delay_seconds = var.azure_notation_readiness_probe_initial_delay_seconds
    azure_notation_readiness_probe_period_seconds       = var.azure_notation_readiness_probe_period_seconds
    azure_notation_readiness_probe_timeout_seconds      = var.azure_notation_readiness_probe_timeout_seconds
    azure_notation_readiness_probe_success_threshold    = var.azure_notation_readiness_probe_success_threshold
    azure_notation_readiness_probe_failure_threshold    = var.azure_notation_readiness_probe_failure_threshold
    azure_notation_security_context_run_as_user         = var.azure_notation_security_context_run_as_user
    azure_notation_security_context_run_as_group        = var.azure_notation_security_context_run_as_group
    azure_notation_security_context_allow_privilege_escalation = var.azure_notation_security_context_allow_privilege_escalation
    azure_notation_security_context_read_only_root_filesystem  = var.azure_notation_security_context_read_only_root_filesystem
    azure_notation_dir                          = var.azure_notation_dir
    azure_notation_default_trust_policy         = var.azure_notation_default_trust_policy
    azure_notation_mount_path                   = var.azure_notation_mount_path
    azure_notation_aws_region                   = var.azure_notation_aws_region
    azure_notation_service_port                 = var.azure_notation_service_port
    azure_notation_service_target_port          = var.azure_notation_service_target_port
    azure_notation_service_account_name         = var.azure_notation_service_account_name
  })

  depends_on = [
    helm_release.kyverno,
    kubectl_manifest.kyverno_azure_notation_sa
  ]
}

# Trust Policy
resource "kubectl_manifest" "kyverno_trust_policy" {
  count = var.enable_notation_azure ? 1 : 0

  yaml_body = var.custom_trust_policy_file != "" ? (
    endswith(var.custom_trust_policy_file, ".yaml") || endswith(var.custom_trust_policy_file, ".yml") ? 
      file(var.custom_trust_policy_file) : 
      templatefile(var.custom_trust_policy_file, {
        # Map to template-required keys
        trust_policy_name                        = var.trust_policy_name
        trust_policy_namespace                   = var.trust_policy_namespace
        azure_signer_trust_policy_name           = var.azure_signer_trust_policy_name
        trust_policy_registry_scopes             = yamlencode(var.trust_policy_registry_scopes)
        trust_policy_signature_verification_level = var.trust_policy_signature_verification_level
        azure_signer_trust_store_name            = var.azure_signer_trust_store_name
        trusted_identities                       = yamlencode(var.trusted_identities)
        trust_policy_version                     = var.trust_policy_version
      })
  ) : templatefile("${path.module}/kyverno-trust-policy.tpl", {
    trust_policy_name                        = var.trust_policy_name
    trust_policy_namespace                   = var.trust_policy_namespace
    azure_signer_trust_policy_name           = var.azure_signer_trust_policy_name
    trust_policy_registry_scopes             = yamlencode(var.trust_policy_registry_scopes)
    trust_policy_signature_verification_level = var.trust_policy_signature_verification_level
    azure_signer_trust_store_name            = var.azure_signer_trust_store_name
    trusted_identities                       = yamlencode(var.trusted_identities)
    trust_policy_version                     = var.trust_policy_version
  })

  depends_on = [
    helm_release.kyverno,
    kubectl_manifest.notation_trustpolicies_crd,
    kubectl_manifest.notation_truststores_crd
  ]
}

# Trust Store
resource "kubectl_manifest" "kyverno_trust_store" {
  count = var.enable_notation_azure ? 1 : 0

  yaml_body = var.custom_trust_store_file != "" ? (
    endswith(var.custom_trust_store_file, ".yaml") || endswith(var.custom_trust_store_file, ".yml") ? 
      file(var.custom_trust_store_file) : 
      templatefile(var.custom_trust_store_file, {
        trust_store_name = var.trust_store_name
        trust_store_namespace = var.trust_store_namespace
        trust_store_ca_bundle = indent(4, var.trust_store_ca_bundle)
        trust_store_type = var.trust_store_type
      })
  ) : templatefile("${path.module}/kyverno-trust-store.tpl", {
    trust_store_name = var.trust_store_name
    trust_store_namespace = var.trust_store_namespace
    trust_store_ca_bundle = indent(4, var.trust_store_ca_bundle)
    trust_store_type = var.trust_store_type
  })

  depends_on = [
    helm_release.kyverno,
    kubectl_manifest.notation_truststores_crd
  ]
}

# -------------------------------------------------------------------
# Kyverno Policy Resources: ConfigMap and Secret
# -------------------------------------------------------------------

# Locals for processing base images list and public key
locals {
  # Process baseimages: use file if provided, otherwise use list variable
  # The file should contain a JSON array of allowed base images
  baseimages_json = var.baseimages_configmap_file != "" ? (
    file(var.baseimages_configmap_file)
  ) : (
    length(var.baseimages_allowed_list) > 0 ? jsonencode(var.baseimages_allowed_list) : "[]"
  )
  
  # Use public key directly if provided, otherwise extract from certificate
  # Note: For Kyverno verifyImages with Cosign, we need the public key in PEM format
  # If a certificate is provided, it needs to be converted to a public key
  # The certificate variable can contain either a certificate or already-extracted public key
  image_signing_public_key_content = var.image_signing_public_key != "" ? var.image_signing_public_key : var.image_signing_certificate
}

# ConfigMap for allowed base images (required by allowed-base-images policy)
resource "kubernetes_config_map" "baseimages" {
  count = var.create_baseimages_configmap && var.install_policies ? 1 : 0

  metadata {
    name      = "baseimages"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name"       = "kyverno"
      "app.kubernetes.io/component"  = "policy-resource"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  data = {
    allowedbaseimages = local.baseimages_json
  }

  depends_on = [
    helm_release.kyverno
  ]
}

# Secret for image signing public key (required by check-images policy)
# The secret stores the public key in PEM format for Cosign verification
resource "kubernetes_secret" "image_signing_public_key" {
  count = var.create_image_signing_secret && var.install_policies && local.image_signing_public_key_content != "" ? 1 : 0

  metadata {
    name      = "image-signing-public-key"
    namespace = var.namespace
    labels = {
      "app.kubernetes.io/name"       = "kyverno"
      "app.kubernetes.io/component"  = "policy-resource"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  # Store the public key as plain text (Terraform will base64 encode it automatically)
  # The key name "publickey.pem" matches what the Kyverno policy expects
  data = {
    "publickey.pem" = local.image_signing_public_key_content
  }

  type = "Opaque"

  depends_on = [
    helm_release.kyverno
  ]
}

# -------------------------------------------------------------------
# Federated Identity Credentials for Workload Identity
# -------------------------------------------------------------------
# Create federated identity credentials for Kyverno controllers
# This allows the service accounts to authenticate to Azure using OIDC

locals {
  kyverno_controllers = {
    admission-controller = {
      service_account = "kyverno-admission-controller"
      name            = "kyverno-admission-controller-fed-cred"
    }
    background-controller = {
      service_account = "kyverno-background-controller"
      name            = "kyverno-background-controller-fed-cred"
    }
    reports-controller = {
      service_account = "kyverno-reports-controller"
      name            = "kyverno-reports-controller-fed-cred"
    }
  }
}

# Data source to get managed identity by resource ID
data "azurerm_user_assigned_identity" "kyverno_managed_identity" {
  count = var.create_federated_identity_credentials && var.managed_identity_resource_id != "" ? 1 : 0

  name                = split("/", var.managed_identity_resource_id)[8]
  resource_group_name = split("/", var.managed_identity_resource_id)[4]
}

# Federated Identity Credentials for all three Kyverno controllers
resource "azurerm_federated_identity_credential" "kyverno_controllers" {
  for_each = var.create_federated_identity_credentials && var.aks_oidc_issuer_url != "" && var.managed_identity_resource_id != "" ? local.kyverno_controllers : {}

  name                = each.value.name
  resource_group_name = var.resource_group_name
  parent_id           = data.azurerm_user_assigned_identity.kyverno_managed_identity[0].id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = var.aks_oidc_issuer_url
  subject             = "system:serviceaccount:${var.namespace}:${each.value.service_account}"

  depends_on = [
    helm_release.kyverno,
    data.azurerm_user_assigned_identity.kyverno_managed_identity
  ]
}