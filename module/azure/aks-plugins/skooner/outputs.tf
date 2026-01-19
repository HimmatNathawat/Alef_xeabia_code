output "skooner_namespace" {
  description = "Name of the Skooner namespace"
  value       = var.enable_skooner ? helm_release.skooner[0].namespace : null
}

output "skooner_release_name" {
  description = "Name of the Skooner Helm release"
  value       = var.enable_skooner ? helm_release.skooner[0].name : null
}

output "skooner_status" {
  description = "Status of the Skooner installation"
  value       = var.enable_skooner ? helm_release.skooner[0].status : null
}

output "skooner_ingress_host" {
  description = "Skooner ingress host"
  value       = var.enable_skooner ? helm_release.skooner[0].values : null
}
