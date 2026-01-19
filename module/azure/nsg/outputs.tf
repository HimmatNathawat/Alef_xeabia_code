output "nsg_id" {
  description = "ID of the Network Security Group"
  value       = azurerm_network_security_group.nsg.id
}

output "nsg_name" {
  description = "Name of the Network Security Group"
  value       = azurerm_network_security_group.nsg.name
}

output "nsg_location" {
  description = "Location of the Network Security Group"
  value       = azurerm_network_security_group.nsg.location
}

output "security_rules" {
  description = "List of security rules in the NSG"
  value       = azurerm_network_security_rule.rules
} 

output "nsg_association_id" {
  description = "ID of the NSG association with subnet (if subnet_id provided)"
  value       = length(azurerm_subnet_network_security_group_association.nsg_association) > 0 ? azurerm_subnet_network_security_group_association.nsg_association[0].id : null
}