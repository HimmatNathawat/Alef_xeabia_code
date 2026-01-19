
output "maintenance_configuration_id" {
  value = module.update_manager.maintenance_configuration_id
}

output "vm_assignment_ids" {
  description = "Map of VM name to maintenance assignment resource IDs."
  value       = module.update_manager.vm_assignment_ids
}

output "target_virtual_machine_ids" {
  description = "List of VM resource IDs targeted for patching."
  value       = module.update_manager.target_virtual_machine_ids
}
 