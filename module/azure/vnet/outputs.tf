output "vnet_id" {
  description = "The ID of the virtual network"
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "The name of the virtual network"
  value       = azurerm_virtual_network.this.name
}

output "vnet_address_space" {
  description = "The address space of the virtual network"
  value       = azurerm_virtual_network.this.address_space
}

output "ddos_protection_plan_id" {
  description = "The ID of the DDoS protection plan (either created, referenced, or global)"
  value       = var.enable_ddos_protection ? (
    var.use_global_ddos_plan ? var.global_ddos_plan_id : (
      var.ddos_protection_plan_id != null ? var.ddos_protection_plan_id : azurerm_network_ddos_protection_plan.this[0].id
    )
  ) : null
}

output "ddos_protection_plan_name" {
  description = "The name of the DDoS protection plan (if created or global)"
  value       = var.enable_ddos_protection ? (
    var.use_global_ddos_plan ? "global-ddos-protection-plan" : (
      var.ddos_protection_plan_id == null ? azurerm_network_ddos_protection_plan.this[0].name : null
    )
  ) : null
}

output "ddos_protection_enabled" {
  description = "Whether DDoS protection is enabled on the virtual network"
  value       = var.enable_ddos_protection
} 
