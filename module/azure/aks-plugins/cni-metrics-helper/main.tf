# CNI Metrics Helper Module for Azure AKS
# Deploys a custom metrics collection solution for Azure CNI

# Custom Metrics Collection Deployment
resource "kubernetes_deployment" "cni_metrics_helper" {
  count = var.install_cni_metrics_helper ? 1 : 0

  metadata {
    name      = var.cni_metrics_helper_release_name
    namespace = var.namespace
    labels = {
      app = var.cni_metrics_helper_release_name
    }
  }

  spec {
    replicas = 1

    selector {
      match_labels = {
        app = var.cni_metrics_helper_release_name
      }
    }

    template {
      metadata {
        labels = {
          app = var.cni_metrics_helper_release_name
        }
        annotations = {
          "seccomp.security.alpha.kubernetes.io/pod" = "runtime/default"
          "container.apparmor.security.beta.kubernetes.io/cni-metrics-helper" = "runtime/default"
        }
      }

             spec {
               service_account_name = kubernetes_service_account.cni_metrics_helper[0].metadata[0].name

               volume {
                 name = "tmp-volume"
                 empty_dir {}
               }

              container {
                name  = "cni-metrics-helper"
                image = var.kubectl_image

                command = ["/bin/sh"]
                 args = [
                   "-c",
                   "while true; do kubectl get nodes -o json > /tmp/nodes.json; echo 'Nodes collected at $(date)'; sleep 30; done"
                 ]

                resources {
                  limits = {
                    cpu    = "100m"
                    memory = "128Mi"
                  }
                  requests = {
                    cpu    = "50m"
                    memory = "64Mi"
                  }
                }

                liveness_probe {
                  exec {
                    command = ["/bin/sh", "-c", "pgrep -f 'kubectl get nodes' || exit 1"]
                  }
                  initial_delay_seconds = 30
                  period_seconds        = 30
                  timeout_seconds       = 5
                  success_threshold     = 1
                  failure_threshold     = 3
                }

                readiness_probe {
                  exec {
                    command = ["/bin/sh", "-c", "test -f /tmp/nodes.json"]
                  }
                  initial_delay_seconds = 10
                  period_seconds        = 10
                  timeout_seconds       = 3
                  success_threshold     = 1
                  failure_threshold     = 3
                }

                volume_mount {
                  name       = "tmp-volume"
                  mount_path = "/tmp"
                }

                security_context {
                  run_as_non_root             = true
                  run_as_user                 = 65534
                  read_only_root_filesystem   = true
                  allow_privilege_escalation  = false
                  
                  capabilities {
                    drop = ["ALL"]
                  }
                  
                  seccomp_profile {
                    type = "RuntimeDefault"
                  }
                }
              }

        security_context {
          run_as_non_root = true
          run_as_user     = 65534
          
          seccomp_profile {
            type = "RuntimeDefault"
          }
        }
      }
    }
  }

  depends_on = [var.aks_cluster_dependency]
}

# Service Account
resource "kubernetes_service_account" "cni_metrics_helper" {
  count = var.install_cni_metrics_helper ? 1 : 0

  metadata {
    name      = var.cni_metrics_helper_release_name
    namespace = var.namespace
  }
}

# ClusterRole
resource "kubernetes_cluster_role" "cni_metrics_helper" {
  count = var.install_cni_metrics_helper ? 1 : 0

  metadata {
    name = var.cni_metrics_helper_release_name
  }

  rule {
    api_groups = [""]
    resources  = ["nodes"]
    verbs      = ["get", "list", "watch"]
  }
}

# ClusterRoleBinding
resource "kubernetes_cluster_role_binding" "cni_metrics_helper" {
  count = var.install_cni_metrics_helper ? 1 : 0

  metadata {
    name = var.cni_metrics_helper_release_name
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.cni_metrics_helper[0].metadata[0].name
  }

  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.cni_metrics_helper[0].metadata[0].name
    namespace = var.namespace
  }
}
