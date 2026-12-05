output "ids" {
  value = { for k, n in azurerm_network_interface.this : k => n.id }
}

output "private_ip_addresses" {
  value = { for k, n in azurerm_network_interface.this : k => n.private_ip_address }
}
