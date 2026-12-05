output "ids" {
  value = { for k, vm in azurerm_linux_virtual_machine.this : k => vm.id }
}

output "names" {
  value = { for k, vm in azurerm_linux_virtual_machine.this : k => vm.name }
}

output "private_ip_addresses" {
  value = { for k, vm in azurerm_linux_virtual_machine.this : k => vm.private_ip_address }
}

output "principal_ids" {
  value = { for k, vm in azurerm_linux_virtual_machine.this : k => try(vm.identity[0].principal_id, null) }
}
