output "resource_group_name" {
  description = "Linux VM resource group."
  value       = module.resource_group.name
}

output "vm_id" {
  description = "Linux VM resource ID."
  value       = module.linux_virtual_machine.ids["linux01"]
}

output "vm_private_ip" {
  description = "Private IP address of the Linux VM."
  value       = module.linux_virtual_machine.private_ip_addresses["linux01"]
}

output "vm_public_ip" {
  description = "Public IPv4 address attached to the Linux VM."
  value       = var.enable_public_ip ? module.public_ip.ip_addresses["linux01"] : null
}

output "vm_name" {
  description = "Linux VM name."
  value       = module.linux_virtual_machine.names["linux01"]
}

output "managed_identity_principal_id" {
  description = "System-assigned managed identity principal ID."
  value       = module.linux_virtual_machine.principal_ids["linux01"]
}
