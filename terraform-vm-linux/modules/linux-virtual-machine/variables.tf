variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "ssh_public_key" {
  type      = string
  default   = null
  sensitive = true
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "managed_disk_ids" {
  type    = map(string)
  default = {}
}

variable "virtual_machines" {
  type = map(object({
    name                    = string
    size                    = string
    admin_username          = string
    admin_password          = optional(string)
    network_interface_id    = string
    zone                    = optional(string)
    enable_managed_identity = optional(bool, true)
    os_disk_caching         = optional(string, "ReadWrite")
    os_disk_storage_type    = optional(string, "StandardSSD_LRS")
    os_disk_size_gb         = optional(number, 64)
    custom_data             = optional(string)
    tags                    = optional(map(string), {})
    image = object({
      publisher = string
      offer     = string
      sku       = string
      version   = optional(string, "latest")
    })
    data_disks = optional(list(any), [])
  }))
}
