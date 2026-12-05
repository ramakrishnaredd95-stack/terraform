resource "azurerm_linux_virtual_machine" "this" {
  for_each = var.virtual_machines

  name                            = each.value.name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  size                            = each.value.size
  admin_username                  = each.value.admin_username
  admin_password                  = each.value.admin_password
  network_interface_ids           = [each.value.network_interface_id]
  disable_password_authentication = each.value.admin_password == null
  tags                            = merge(var.tags, each.value.tags)

  dynamic "admin_ssh_key" {
    # Use a map with a stable, non-sensitive key. Terraform resource for_each
    # cannot use the numeric-list pattern here when the condition is derived
    # from a sensitive input variable.
    for_each = nonsensitive(var.ssh_public_key) != null ? { ssh = true } : {}
    content {
      username   = each.value.admin_username
      public_key = var.ssh_public_key
    }
  }

  os_disk {
    name                 = "${each.value.name}-osdisk"
    caching              = each.value.os_disk_caching
    storage_account_type = each.value.os_disk_storage_type
    disk_size_gb         = each.value.os_disk_size_gb
  }

  source_image_reference {
    publisher = each.value.image.publisher
    offer     = each.value.image.offer
    sku       = each.value.image.sku
    version   = each.value.image.version
  }

  boot_diagnostics {}

  dynamic "identity" {
    for_each = each.value.enable_managed_identity ? { identity = true } : {}
    content {
      type = "SystemAssigned"
    }
  }
}
