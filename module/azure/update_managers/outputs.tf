 
output "maintenance_configuration_id" {
  value = azurerm_maintenance_configuration.monthly_patching.id
}
 
output "vm_assignment_ids" {
  description = "Map of VM name to maintenance assignment resource IDs."
  value       = { for name, vm in azurerm_maintenance_assignment_virtual_machine.vm : name => vm.id }
}

output "target_virtual_machine_ids" {
  description = "List of VM resource IDs included in maintenance assignments."
  value       = values(local.vm_ids)
}
 