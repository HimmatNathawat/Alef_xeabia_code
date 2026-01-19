output "registered_providers" {
  description = "Map of registered resource providers"
  value = {
    for k, v in azurerm_resource_provider_registration.this : k => {
      name = v.name
      id   = v.id
    }
  }
}

