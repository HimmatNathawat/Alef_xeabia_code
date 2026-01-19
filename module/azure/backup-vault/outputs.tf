# Azure Backup Vault Outputs

output "backup_vault_id" {
  description = "ID of the backup vault"
  value       = azurerm_recovery_services_vault.this.id
}

output "backup_vault_name" {
  description = "Name of the backup vault"
  value       = azurerm_recovery_services_vault.this.name
}

output "backup_vault_location" {
  description = "Location of the backup vault"
  value       = azurerm_recovery_services_vault.this.location
}

output "vm_backup_policy_id" {
  description = "ID of the VM backup policy"
  value       = var.create_vm_backup_policy ? azurerm_backup_policy_vm.vm_policy[0].id : null
}

output "vm_backup_policy_name" {
  description = "Name of the VM backup policy"
  value       = var.create_vm_backup_policy ? azurerm_backup_policy_vm.vm_policy[0].name : null
}

output "vm_backup_instance_ids" {
  description = "Map of VM names to their backup instance IDs"
  value       = { for k, v in azurerm_backup_protected_vm.vm_backup : k => v.id }
}

output "vm_backup_instance_names" {
  description = "Map of VM names to their backup instance names"
  value       = { for k, v in azurerm_backup_protected_vm.vm_backup : k => v.name }
}
