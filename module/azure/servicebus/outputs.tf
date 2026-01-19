output "namespace_id" {
  description = "Service Bus Namespace ID"
  value       = azurerm_servicebus_namespace.sbns.id
}

output "namespace_name" {
  description = "Service Bus Namespace Name"
  value       = azurerm_servicebus_namespace.sbns.name
}

output "queue_id" {
  description = "Service Bus Queue ID"
  value       = azurerm_servicebus_queue.queue.id
}

output "topic_id" {
  description = "Service Bus Topic ID"
  value       = azurerm_servicebus_topic.topic.id
}

output "subscription_id" {
  description = "Service Bus Subscription ID"
  value       = azurerm_servicebus_subscription.sub.id
}
