output "client_id" {
  value       = azuread_application.this.client_id
  description = "Client ID to use in GitHub Actions"
}

output "object_id" {
  value       = azuread_service_principal.this.object_id
  description = "SP Object ID (for debugging/role assignments)"
}
