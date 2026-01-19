# Linkerd service mesh installation for AKS

locals {
  values_files = var.linkerd_values_file != "" ? [file(var.linkerd_values_file)] : []
  namespace_labels = merge(
    {
      "config.linkerd.io/admission-webhooks" = "disabled"
    },
    var.additional_namespace_labels
  )
  control_plane_values = var.install_linkerd ? [
    yamlencode({
      identityTrustAnchorsPEM = tls_self_signed_cert.trustanchor_cert[0].cert_pem
      identity = {
        issuer = {
          crtExpiry = tls_locally_signed_cert.issuer_cert[0].validity_end_time
          tls = {
            crtPEM = tls_locally_signed_cert.issuer_cert[0].cert_pem
            keyPEM = tls_private_key.issuer_key[0].private_key_pem
          }
        }
      }
    })
  ] : []
}

resource "kubernetes_namespace" "linkerd_namespace" {
  count = var.install_linkerd ? 1 : 0

  metadata {
    name   = var.namespace
    labels = local.namespace_labels
  }

  depends_on = [var.aks_cluster_dependency]
}

# Linkerd CRDs
resource "helm_release" "linkerd_crd" {
  count = var.install_linkerd ? 1 : 0

  name       = var.linkerd_crd_release_name
  namespace  = var.namespace
  repository = var.linkerd_helm_repository
  chart      = var.linkerd_crd_chart
  version    = var.linkerd_crd_helm_version
  values     = local.values_files

  depends_on = [kubernetes_namespace.linkerd_namespace]
}

# Linkerd control plane
resource "helm_release" "linkerd_control_plane" {
  count = var.install_linkerd ? 1 : 0

  name       = var.linkerd_control_plane_release_name
  namespace  = var.namespace
  repository = var.linkerd_helm_repository
  chart      = var.linkerd_control_plane_chart
  version    = var.linkerd_control_plane_helm_version
  values     = concat(local.values_files, local.control_plane_values)

  # Upgrade-safe behavior
  atomic          = var.atomic
  wait            = var.wait
  timeout         = var.helm_timeout
  cleanup_on_fail = var.cleanup_on_fail

  # Deployment options
  force_update  = var.force_update
  recreate_pods = var.recreate_pods
  replace       = var.replace

  depends_on = [
    helm_release.linkerd_crd
  ]
}