output "app_id" {
  value = azuread_application.app.client_id
}

output "sp_id" {
  value = azuread_service_principal.sp.id
}

output "object_id" {
  value = azuread_application.app.object_id
}

output "client_secret" {
  value     = try(azuread_application_password.secret[0].value, null)
  sensitive = true
}
