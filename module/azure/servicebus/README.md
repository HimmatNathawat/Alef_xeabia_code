# Service Bus Module

This module creates an Azure Service Bus namespace with queues, topics, subscriptions, and authorization rules.

## Files

### `main.tf`

Contains the main resource definitions:

- **azurerm_servicebus_namespace**: Creates the Service Bus namespace with:
  - Configurable SKU (Basic, Standard, Premium)
  - Capacity configuration
  - Premium messaging partitions
  - Public network access disabled
- **azurerm_servicebus_queue**: Creates a queue with:
  - Max delivery count
  - Lock duration
  - Duplicate detection
- **azurerm_servicebus_topic**: Creates a topic for pub/sub messaging
- **azurerm_servicebus_subscription**: Creates a subscription to the topic
- **azurerm_servicebus_namespace_authorization_rule**: Authorization rules for the namespace
- **azurerm_servicebus_queue_authorization_rule**: Authorization rules for the queue
- **azurerm_servicebus_topic_authorization_rule**: Authorization rules for the topic
- **azurerm_servicebus_subscription_authorization_rule**: Authorization rules for the subscription

Key features:

- Multiple messaging patterns (queues and topics)
- Duplicate detection
- Authorization rules for fine-grained access control
- Lifecycle management

### `variables.tf`

Defines input variables:

- **servicebus_namespace_name**: Name of the namespace
- **resource_group_name**: Resource group name
- **location**: Azure region
- **sku**: SKU (Basic, Standard, Premium)
- **capacity**: Messaging units (for premium)
- **premium_partitions**: Premium messaging partitions
- **queue_name**: Name of the queue
- **topic_name**: Name of the topic
- **subscription_name**: Name of the subscription
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **servicebus_namespace_id**: ID of the namespace
- **servicebus_namespace_name**: Name of the namespace
- **servicebus_queue_id**: ID of the queue
- **servicebus_topic_id**: ID of the topic
- **servicebus_subscription_id**: ID of the subscription
- Authorization rule outputs for send/listen access keys
