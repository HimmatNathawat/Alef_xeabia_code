output "service_plan_id" {
  description = "The ID of the App Service plan."
  value       = azurerm_service_plan.plan.id
}

output "service_plan_name" {
  description = "The name of the App Service plan."
  value       = azurerm_service_plan.plan.name
}
