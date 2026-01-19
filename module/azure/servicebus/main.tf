resource "azurerm_servicebus_namespace" "sbns" {
  name                = var.servicebus_namespace_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku
  capacity            = var.capacity
  premium_messaging_partitions    = var.premium_partitions
  public_network_access_enabled = false

  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

    lifecycle {
     prevent_destroy = true
     ignore_changes = [tags["Created"]]
   }
}

resource "azurerm_servicebus_queue" "queue" {
  name                               = var.queue_name
  namespace_id                       = azurerm_servicebus_namespace.sbns.id
  max_delivery_count                  = 10
  lock_duration                       = "PT30S"
  requires_duplicate_detection        = true
  duplicate_detection_history_time_window = "PT10M"
}

resource "azurerm_servicebus_topic" "topic" {
  name         = var.topic_name
  namespace_id = azurerm_servicebus_namespace.sbns.id
}

resource "azurerm_servicebus_subscription" "sub" {
  name     = var.subscription_name
  topic_id = azurerm_servicebus_topic.topic.id
  max_delivery_count = 10
  lock_duration      = "PT30S"
}

resource "azurerm_servicebus_namespace_authorization_rule" "ns_auth" {
  name         = "ns-send-listen"
  namespace_id = azurerm_servicebus_namespace.sbns.id
  listen       = true
  send         = true
  manage       = false
}

resource "azurerm_servicebus_queue_authorization_rule" "queue_auth" {
  name     = "queue-send"
  queue_id = azurerm_servicebus_queue.queue.id
  send     = true
  listen   = false
  manage   = false
}
