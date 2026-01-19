# resource "kubernetes_namespace" "namespaces" {
#   for_each = var.create_custom_namespaces ? toset(var.managed_namespaces) : []

#   metadata {
#     name = each.key
#     labels = {
#       "app.kubernetes.io/managed-by" = "terraform"
#       "environment"                  = "prod"
#       "owner"                        = "devops-team"
#       "project"                      = "aks-migration"
#       "purpose"                      = "prod-infrastructure"
#       "build"                        = "iac"
#       "data-classification"          = "non-pii"
#       "crown-jewel"                  = "yes"
#       "bia"                          = "medium"
#       "modified-by"                  = "terraform"
#     }
#   }
# }


resource "kubernetes_namespace" "namespaces" {
  for_each = var.create_custom_namespaces ? toset(var.managed_namespaces) : []

  metadata {
    name = each.key

  }
}