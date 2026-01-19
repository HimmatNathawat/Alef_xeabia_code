output "eventhub_namespace_id" {
  description = "Event Hub Namespace resource id"
  value       = azurerm_eventhub_namespace.namespace.id
}

output "eventhub_namespace_name" {
  description = "Event Hub Namespace name"
  value       = azurerm_eventhub_namespace.namespace.name
}

output "eventhub_id" {
  description = "Event Hub entity id"
  value       = azurerm_eventhub.eventhub.id
}

output "eventhub_name" {
  description = "Event Hub entity name"
  value       = azurerm_eventhub.eventhub.name
}

output "consumer_group_id" {
  description = "Consumer group id"
  value       = azurerm_eventhub_consumer_group.consumer_group.id
}

output "consumer_group_name" {
  description = "Consumer group name"
  value       = azurerm_eventhub_consumer_group.consumer_group.name
}
