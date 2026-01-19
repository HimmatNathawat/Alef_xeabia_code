
# Outputs
output "pg_qa_vpc_id" {
  description = "Aiven VPC ID for pg-qa"
  value       = aiven_project_vpc.pg_qa_vpc.id
}

output "alef_qa_vpc_id" {
  description = "Aiven VPC ID for alef-qa"
  value       = aiven_project_vpc.alef_qa_vpc.id
}

output "pg_qa_peering_state" {
  description = "Peering state info for pg-qa"
  value       = aiven_azure_vpc_peering_connection.pg_qa_peering.state_info
  sensitive   = true
}

output "alef_qa_peering_state" {
  description = "Peering state info for alef-qa"
  value       = aiven_azure_vpc_peering_connection.alef_qa_peering.state_info
  sensitive   = true
}