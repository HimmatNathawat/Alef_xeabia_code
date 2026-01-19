# # Redis Cache Outputs
output "redis_cache_id" {
  description = "The Redis Cache ID from the redis-cache module"
  value       = module.redis_cache.redis_cache_id
}