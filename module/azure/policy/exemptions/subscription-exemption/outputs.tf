output "exemption_id" {
  description = "ID of the policy exemption"
  value       = azurerm_subscription_policy_exemption.exemption.id
}

output "exemption_name" {
  description = "Name of the policy exemption"
  value       = azurerm_subscription_policy_exemption.exemption.name
}

output "subscription_id" {
  description = "Subscription ID where the exemption is applied"
  value       = data.azurerm_subscription.target.id
}

