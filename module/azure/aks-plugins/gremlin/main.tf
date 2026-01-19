locals {
  release_name    = var.helm_release_name != "" ? var.helm_release_name : "gremlin"
  namespace       = var.namespace != "" ? var.namespace : "gremlin"
  chart_name      = var.chart_name != "" ? var.chart_name : "gremlin"
  repository      = var.helm_repository != "" ? var.helm_repository : "https://helm.gremlin.com/"
  chart_version   = var.chart_version != "" ? var.chart_version : null
  values_files    = var.gremlin_values_file != "" ? [file(var.gremlin_values_file)] : []
  team_secret_key = var.gremlin_team_secret_key != "" ? var.gremlin_team_secret_key : "gremlin.secret.teamSecret"
  team_secret_sets = var.gremlin_team_secret != "" ? [
    {
      name  = local.team_secret_key
      value = var.gremlin_team_secret
    }
  ] : []

  extra_secret_sets = [
    for k, v in var.extra_set_sensitive : {
      name  = k
      value = v
    }
  ]

  combined_secret_sets = concat(local.team_secret_sets, local.extra_secret_sets)
}

resource "helm_release" "gremlin" {
  count = var.install_gremlin ? 1 : 0

  name             = local.release_name
  repository       = local.repository
  chart            = local.chart_name
  version          = local.chart_version
  namespace        = local.namespace
  create_namespace = var.create_namespace

  values = local.values_files

  timeout    = var.helm_timeout
  wait       = var.helm_wait
  force_update = var.helm_force_update
  replace      = var.helm_replace
  cleanup_on_fail = var.helm_cleanup_on_fail

  set_sensitive = local.combined_secret_sets
}

