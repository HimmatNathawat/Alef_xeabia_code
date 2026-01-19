output "budget_id" {
  description = "ID of the budget alert"
  value       = azurerm_consumption_budget_subscription.budget.id
}

output "budget_name" {
  description = "Name of the budget alert"
  value       = azurerm_consumption_budget_subscription.budget.name
}

output "budget_amount" {
  description = "Budget amount configured"
  value       = azurerm_consumption_budget_subscription.budget.amount
}

output "subscription_id" {
  description = "Subscription ID the budget is applied to"
  value       = azurerm_consumption_budget_subscription.budget.subscription_id
}