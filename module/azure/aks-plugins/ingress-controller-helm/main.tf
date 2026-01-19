resource "helm_release" "ingress" {
  count = var.enable_ingress_controller ? 1 : 0

  name             = var.ingress_helm_release_name
  repository       = var.ingress_helm_repository
  chart            = var.ingress_helm_chart
  namespace        = var.ingress_namespace
  create_namespace = true

  # optional version
  version = var.ingress_helm_version != "" ? var.ingress_helm_version : null

  # values file if provided
  values = var.ingress_helm_values_file != "" ? [file(var.ingress_helm_values_file)] : []

    # Upgrade-safe behavior
  atomic           = true
  wait             = true
  timeout          = 600
  cleanup_on_fail  = true

  # MUST be false to avoid delete/recreate
  force_update     = false
  recreate_pods    = false
  replace          = false
  depends_on = [var.aks_cluster_dependency]
}

# Create a minimal ClusterRole for ingress controller with least privilege
resource "kubernetes_cluster_role" "ingress_controller" {
  count = var.enable_ingress_controller && var.ingress_grant_cluster_admin ? 1 : 0

  metadata {
    name = "${var.ingress_helm_release_name}-controller"
  }

  rule {
    api_groups = [""]
    resources  = ["configmaps", "endpoints", "nodes", "pods", "secrets", "namespaces"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = ["coordination.k8s.io"]
    resources  = ["leases"]
    verbs      = ["list", "watch"]
  }

  rule {
    api_groups = [""]
    resources  = ["nodes"]
    verbs      = ["get"]
  }

  rule {
    api_groups = [""]
    resources  = ["services"]
    verbs      = ["get", "list", "watch"]
  }

  rule {
    api_groups = ["networking.k8s.io"]
    resources  = ["ingresses"]
    verbs      = ["get", "list", "watch"]
  }

  rule {
    api_groups = [""]
    resources  = ["events"]
    verbs      = ["create", "patch"]
  }

  rule {
    api_groups = ["networking.k8s.io"]
    resources  = ["ingresses/status"]
    verbs      = ["update"]
  }

  rule {
    api_groups = ["networking.k8s.io"]
    resources  = ["ingressclasses"]
    verbs      = ["get", "list", "watch"]
  }

  rule {
    api_groups = ["discovery.k8s.io"]
    resources  = ["endpointslices"]
    verbs      = ["list", "watch", "get"]
  }
}

# Create Role for namespace-specific permissions
resource "kubernetes_role" "ingress_controller_namespace" {
  count = var.enable_ingress_controller && var.ingress_grant_cluster_admin ? 1 : 0

  metadata {
    name      = "${var.ingress_helm_release_name}-controller"
    namespace = var.ingress_namespace
  }

  rule {
    api_groups = [""]
    resources  = ["configmaps", "pods", "secrets", "endpoints"]
    verbs      = ["get"]
  }

  rule {
    api_groups = [""]
    resources  = ["services"]
    verbs      = ["get"]
  }

  rule {
    api_groups = ["networking.k8s.io"]
    resources  = ["ingresses"]
    verbs      = ["get"]
  }

  rule {
    api_groups = [""]
    resources  = ["events"]
    verbs      = ["create", "patch"]
  }

  rule {
    api_groups = ["networking.k8s.io"]
    resources  = ["ingresses/status"]
    verbs      = ["update"]
  }

  rule {
    api_groups = ["networking.k8s.io"]
    resources  = ["ingressclasses"]
    verbs      = ["get"]
  }

  rule {
    api_groups = ["discovery.k8s.io"]
    resources  = ["endpointslices"]
    verbs      = ["list", "watch", "get"]
  }
}

# Bind the ClusterRole to the service account
resource "kubernetes_cluster_role_binding" "ingress_controller" {
  count = var.enable_ingress_controller && var.ingress_grant_cluster_admin ? 1 : 0

  metadata {
    name = "${var.ingress_helm_release_name}-controller-binding"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.ingress_controller[0].metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = var.ingress_service_account_name != "" ? var.ingress_service_account_name : var.ingress_helm_release_name
    namespace = var.ingress_namespace
  }

  depends_on = [helm_release.ingress]
}

# Bind the Role to the service account for namespace-specific permissions
resource "kubernetes_role_binding" "ingress_controller_namespace" {
  count = var.enable_ingress_controller && var.ingress_grant_cluster_admin ? 1 : 0

  metadata {
    name      = "${var.ingress_helm_release_name}-controller-namespace-binding"
    namespace = var.ingress_namespace
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "Role"
    name      = kubernetes_role.ingress_controller_namespace[0].metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = var.ingress_service_account_name != "" ? var.ingress_service_account_name : var.ingress_helm_release_name
    namespace = var.ingress_namespace
  }

  depends_on = [helm_release.ingress]
}