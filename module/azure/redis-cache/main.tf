resource "azurerm_redis_cache" "redis" {
  name                 = var.name
  location             = var.location
  resource_group_name  = var.resource_group_name
  sku_name             = var.sku_name
  capacity             = var.capacity
  family               = var.family
  non_ssl_port_enabled = var.non_ssl_port_enabled
  minimum_tls_version  = var.minimum_tls_version

  shard_count         = var.shard_count
  replicas_per_master = var.replicas_per_master
  zones               = var.zones

  public_network_access_enabled = var.public_network_access_enabled

  redis_configuration {
    maxmemory_reserved = var.maxmemory_reserved
    maxmemory_delta    = var.maxmemory_delta
    maxmemory_policy   = var.maxmemory_policy
  }

  dynamic "identity" {
    for_each = var.identity_type != "None" ? [1] : []
    content {
      type = var.identity_type
    }
  }

  # Tags with automatic Created timestamp
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
 
  lifecycle {
    create_before_destroy = true
    ignore_changes = [
      tags["Created"],
      redis_configuration[0].maxmemory_reserved,
      redis_configuration[0].maxmemory_delta
    ]
  }
}

# Diagnostic settings
resource "azurerm_monitor_diagnostic_setting" "redis_diag" {
  name                       = "diag-${azurerm_redis_cache.redis.name}"
  target_resource_id         = azurerm_redis_cache.redis.id
  storage_account_id = var.storage_account_id

  enabled_log {
    category = "ConnectedClientList"
  }

  enabled_metric {
    category = "AllMetrics"
  }
  lifecycle {
    create_before_destroy = true
  }

}
