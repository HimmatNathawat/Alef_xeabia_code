output "strimzi_helm_release_name" {
  description = "Name of the Helm release for Strimzi Kafka operator"
  value       = helm_release.strimzi_kafka_operator.name
}

output "strimzi_namespace" {
  description = "Namespace where Strimzi operator is installed"
  value       = var.strimzi_namespace
}

output "strimzi_chart_version" {
  description = "Version of the Strimzi Kafka operator Helm chart"
  value       = helm_release.strimzi_kafka_operator.version
}

output "strimzi_chart_repository" {
  description = "Helm chart repository URL for Strimzi Kafka operator"
  value       = var.strimzi_chart_repository
}

