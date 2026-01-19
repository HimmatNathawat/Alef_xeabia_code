output "bastion_id" {
  description = "The ID of the Bastion host"
  value       = module.bastion.bastion_id
}

output "bastion_name" {
  description = "The name of the Bastion host"
  value       = module.bastion.bastion_name
}

output "bastion_public_ip" {
  description = "The public IP address of the Bastion host"
  value       = module.bastion.public_ip_address
}

