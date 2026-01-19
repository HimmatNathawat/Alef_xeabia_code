# Log Analytics Workspace Module
# This module creates a Log Analytics workspace with proper tagging and lifecycle management

resource "azurerm_log_analytics_workspace" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = var.sku
  retention_in_days   = var.retention_in_days
  
  # Enable features
  daily_quota_gb = var.daily_quota_gb
  internet_ingestion_enabled = var.internet_ingestion_enabled
  internet_query_enabled     = var.internet_query_enabled
  
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
  
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}
