output "ids" {
  value = { for k, ip in azurerm_public_ip.this : k => ip.id }
}

output "ip_addresses" {
  value = { for k, ip in azurerm_public_ip.this : k => ip.ip_address }
}
