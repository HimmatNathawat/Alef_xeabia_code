
# Outputs
output "alef_gcc_vpc_id" {
  description = "Aiven VPC ID for alef-gcc"
  value       = aiven_project_vpc.alef_gcc_vpc.id
}

output "alef_gcc_peering_state" {
  description = "Peering state info for alef-gcc"
  value       = aiven_azure_vpc_peering_connection.alef_gcc_peering.state_info
  sensitive   = true
}

output "ccl_pg_vpc_id" {
  description = "Aiven VPC ID for ccl-pg"
  value       = aiven_project_vpc.ccl_pg_vpc.id
}

output "ccl_pg_peering_state" {
  description = "Peering state info for ccl-pg"
  value       = aiven_azure_vpc_peering_connection.ccl_pg_peering.state_info
  sensitive   = true
}