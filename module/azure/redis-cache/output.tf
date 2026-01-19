output "redis_cache_id" {
  description = "The ID of the Redis Cache"
  value       = azurerm_redis_cache.redis.id
}

output "redis_hostname" {
  description = "The hostname of the Redis Cache"
  value       = azurerm_redis_cache.redis.hostname
}

output "redis_primary_key" {
  description = "The primary access key for the Redis Cache"
  value       = azurerm_redis_cache.redis.primary_access_key
  sensitive   = true
}

output "redis_secondary_key" {
  description = "The secondary access key for the Redis Cache"
  value       = azurerm_redis_cache.redis.secondary_access_key
  sensitive   = true
}