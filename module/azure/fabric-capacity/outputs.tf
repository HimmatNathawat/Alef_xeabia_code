# ----------------------------------------------------------------------
# Basic Deployment Details
# ----------------------------------------------------------------------

output "deployment_name" {
  description = "The name of the Fabric capacity ARM template deployment."
  value       = azurerm_resource_group_template_deployment.fabric_capacity.name
}


output "resource_group_name" {
  description = "The name of the resource group where the deployment occurred."
  value       = azurerm_resource_group_template_deployment.fabric_capacity.resource_group_name
}

output "location" {
  description = "The location where the Fabric capacity resource is deployed."
  value       = var.location
}

# ----------------------------------------------------------------------
# Tag Information
# ----------------------------------------------------------------------

output "deployment_tags" {
  description = "All tags applied to the deployment, including the Created timestamp."
  value = azurerm_resource_group_template_deployment.fabric_capacity.tags
}

output "output_content" {
  description = "Full ARM template output JSON returned by the deployment (useful for debugging)."
  value       = azurerm_resource_group_template_deployment.fabric_capacity.output_content
  sensitive   = true
}
