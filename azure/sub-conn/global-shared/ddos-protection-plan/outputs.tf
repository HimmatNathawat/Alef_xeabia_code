output "ddos_protection_plan_id" {
  description = "The ID of the global DDoS protection plan"
  value       = module.ddos_protection_plan.ddos_protection_plan_id
}

output "ddos_protection_plan_name" {
  description = "The name of the global DDoS protection plan"
  value       = module.ddos_protection_plan.ddos_protection_plan_name
}

output "ddos_protection_plan_location" {
  description = "The location of the global DDoS protection plan"
  value       = module.ddos_protection_plan.ddos_protection_plan_location
}

output "ddos_protection_plan_resource_group_name" {
  description = "The resource group name of the global DDoS protection plan"
  value       = module.ddos_protection_plan.ddos_protection_plan_resource_group_name
}
