# # Redis Cache Outputs
output "redis_cache_id" {
  description = "The Redis Cache ID from the redis-cache module"
  value       = module.session_store.redis_cache_id
}