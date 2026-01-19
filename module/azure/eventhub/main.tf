
resource "azurerm_eventhub_namespace" "namespace" {
  name                = var.namespace_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  capacity            = 1
  public_network_access_enabled = false
  
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

    lifecycle {
     prevent_destroy = true
     ignore_changes = [tags["Created"]]
   }
}

resource "azurerm_eventhub" "eventhub" {
  name                = var.eventhub_name
  namespace_id        = azurerm_eventhub_namespace.namespace.id
  partition_count     = 2
  message_retention   = 1
  depends_on          = [azurerm_eventhub_namespace.namespace]

}

resource "azurerm_eventhub_consumer_group" "consumer_group" {
  name                = var.consumer_group_name
  namespace_name      = azurerm_eventhub_namespace.namespace.name
  eventhub_name       = azurerm_eventhub.eventhub.name
  resource_group_name = var.resource_group_name
  
  
}
