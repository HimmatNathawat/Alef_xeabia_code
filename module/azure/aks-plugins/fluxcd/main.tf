# FluxCD Module Main Configuration

# Data sources
data "azurerm_kubernetes_cluster" "main" {
  name                = var.cluster_name
  resource_group_name = var.resource_group_name
}

resource "kubernetes_namespace" "flux_system" {
  count = var.install_fluxcd ? 1 : 0

  metadata {
    name = var.fluxcd_namespace

    labels = merge(
      {
        "app.kubernetes.io/name"       = "fluxcd"
        "app.kubernetes.io/instance"   = "fluxcd"
        "app.kubernetes.io/version"    = var.fluxcd_version
        "app.kubernetes.io/component"  = "fluxcd"
        "app.kubernetes.io/part-of"    = "fluxcd"
        "app.kubernetes.io/managed-by" = "terraform"
        "github.com/organization"      = var.github_organization
      },
      var.tags
    )

    annotations = {
      "fluxcd.io/ignore" = "false"
    }
  }
  depends_on = [var.aks_cluster_dependency]
}


resource "kubernetes_namespace" "team" {
  for_each = {
    for ns in var.namespaces :
    ns => ns
    if !(ns == "kube-system" || ns == "kube-public" || ns == "kube-node-lease")
  }

  metadata {
    name = each.value
  }

  depends_on = [var.aks_cluster_dependency]
}

# Generate SSH key pair for Git authentication
resource "tls_private_key" "main" {
  count = var.install_fluxcd ? 1 : 0

  algorithm = "RSA"
  rsa_bits  = 4096

  depends_on = [kubernetes_namespace.flux_system]
}


resource "kubernetes_secret" "main" {
  count = var.install_fluxcd ? 1 : 0

  metadata {
    name      = "flux-sync-repo"
    namespace = var.fluxcd_namespace
    labels = {
      "app.kubernetes.io/name"      = "fluxcd"
      "app.kubernetes.io/instance"  = "fluxcd"
      "app.kubernetes.io/component" = "git-credentials"
      "github.com/organization"     = var.github_organization
    }
  }

  type = "Opaque"

  data = {
    known_hosts    = var.github_known_host
    identity       = tls_private_key.main[0].private_key_pem
    "identity.pub" = tls_private_key.main[0].public_key_openssh
  }

  depends_on = [kubernetes_namespace.flux_system]
}

# FluxCD Helm Installation
resource "helm_release" "flux" {
  count = var.install_fluxcd ? 1 : 0

  repository = "https://fluxcd-community.github.io/helm-charts"
  chart      = "flux2"
  version    = var.fluxcd_version
  name       = "flux"
  namespace  = var.fluxcd_namespace

  depends_on = [kubernetes_namespace.flux_system]
}

# Create GitRepository resources using flux2-sync chart
resource "helm_release" "flux_sync_base_gitrepo" {
  for_each = { for res in var.flux_sync_base_gitrepo : res.name => res }

  repository = "https://fluxcd-community.github.io/helm-charts"
  chart      = "flux2-sync"
  version    = var.fluxcd_sync_version
  name       = each.key
  namespace  = var.fluxcd_namespace

  set = [{
    name  = "gitRepository.spec.secretRef.name"
    value = "flux-sync-repo"
    },
    {
      name  = "gitRepository.spec.interval"
      value = each.value.interval
    },
    {
      name  = "gitRepository.spec.ref.branch"
      value = each.value.branch
    },
    {
      name  = "gitRepository.spec.url"
      value = each.value.url
    },
    {
      name  = "gitRepository.metadata.name"
      value = each.key
  }]

  values = [<<EOF
      kustomization:
        path: "./"
        prune: true
        interval: 10m0s
      EOF
  ]

  depends_on = [helm_release.flux, kubernetes_secret.main]
}

# Create Kustomization resources using flux2-sync chart with path management
resource "helm_release" "flux_sync" {
  for_each = var.install_fluxcd ? var.namespace_repo_mapping : {}

  repository = "https://fluxcd-community.github.io/helm-charts"
  chart      = "flux2-sync"
  version    = var.fluxcd_sync_version

  name      = "${each.key}-kustomization"
  namespace = var.fluxcd_namespace

  # Base sets (GitRepository + Kustomization)
  set = concat([
    # GitRepository
    {
      name  = "gitRepository.metadata.name"
      value = each.value
    },
    {
      name  = "gitRepository.spec.url"
      value = "ssh://git@github.com/${var.github_organization}/${var.repositories[each.value].gitrepo}.git"
    },
    {
      name  = "gitRepository.spec.ref.branch"
      value = var.repositories[each.value].branch
    },
    {
      name  = "gitRepository.spec.secretRef.name"
      value = "flux-sync-repo"
    },
    {
      name  = "gitRepository.spec.interval"
      value = lookup(var.repositories[each.value], "interval", "1m")
    },

    # Kustomization
    {
      name  = "kustomization.spec.path"
      value = "./${var.repositories[each.value].path}"
    },
    {
      name  = "kustomization.spec.targetNamespace"
      value = each.key
    },
    {
      name  = "kustomization.spec.interval"
      value = lookup(var.repositories[each.value], "interval", "5m")
    },
    {
      name  = "kustomization.spec.prune"
      value = tostring(var.kustomization_config.prune)
    },
    {
      name  = "kustomization.spec.wait"
      value = tostring(var.kustomization_config.wait)
    },
    {
      name  = "kustomization.spec.force"
      value = tostring(var.kustomization_config.force)
    }
    ],
    # Optional include list → expand into indexed set entries
    var.repositories[each.value].include != null && length(var.repositories[each.value].include) > 0 ?
    flatten([
      for idx, inc in var.repositories[each.value].include : [
        {
          name  = "gitRepository.spec.include[${idx}].fromPath"
          value = inc.fromPath
        },
        {
          name  = "gitRepository.spec.include[${idx}].repository.name"
          value = inc.repository_name
        },
        {
          name  = "gitRepository.spec.include[${idx}].toPath"
          value = inc.toPath
        }
      ]
    ]) : []
  )

  # Do NOT pass values/heredocs. All config is via 'set' only.
  depends_on = [helm_release.flux, kubernetes_secret.main]
}