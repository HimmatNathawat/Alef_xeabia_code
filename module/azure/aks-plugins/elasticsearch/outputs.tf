output "elasticsearch_helm_release_name" {
  description = "Name of the Helm release for Elasticsearch"
  value       = helm_release.elasticsearch.name
}

output "elasticsearch_namespace" {
  description = "Namespace where Elasticsearch is installed"
  value       = var.elasticsearch_namespace
}

output "elasticsearch_chart_version" {
  description = "Version of the Elasticsearch Helm chart"
  value       = helm_release.elasticsearch.version
}

