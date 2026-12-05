locals {
  base_name           = "${var.project_name}-dev-cac"
  resource_group_name = coalesce(var.resource_group_name, "rg-${local.base_name}")
  vnet_name           = "${local.base_name}-vnet"
  subnet_name         = "${local.base_name}-snet"

  vm = {
    linux01 = {
      name                    = var.vm_name
      size                    = var.vm_size
      admin_username          = var.admin_username
      admin_password          = var.admin_password
      network_interface_id    = module.network_interface.ids["linux01"]
      zone                    = null
      enable_managed_identity = true
      os_disk_caching         = "ReadWrite"
      os_disk_storage_type    = "StandardSSD_LRS"
      os_disk_size_gb         = var.os_disk_size_gb
      custom_data             = null
      tags                    = var.tags
      image = {
        publisher = "Canonical"
        offer     = "ubuntu-24_04-lts"
        sku       = "server"
        version   = "latest"
      }
      data_disks = []
    }
  }
}

module "resource_group" {
  source = "./modules/resource-group"

  name     = local.resource_group_name
  location = var.location
  tags     = var.tags
}

module "virtual_network" {
  source = "./modules/virtual-network"

  name                = local.vnet_name
  location            = var.location
  resource_group_name = module.resource_group.name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

module "subnet" {
  source = "./modules/subnet"

  resource_group_name  = module.resource_group.name
  virtual_network_name = module.virtual_network.name
  subnets = {
    linux = {
      name           = local.subnet_name
      address_prefix = var.subnet_address_prefix
    }
  }
}

module "network_security_group" {
  source = "./modules/network-security-group"

  location            = var.location
  resource_group_name = module.resource_group.name
  network_security_groups = {
    linux = {
      name = "${local.subnet_name}-nsg"
      rules = length(var.allowed_ssh_source_prefixes) > 0 ? {
        allow-ssh-approved-sources = {
          priority                   = 100
          access                     = "Allow"
          protocol                   = "Tcp"
          destination_port_range     = "22"
          source_address_prefixes    = var.allowed_ssh_source_prefixes
          destination_address_prefix = "*"
          description                = "SSH restricted to approved source CIDRs."
        }
      } : {}
    }
  }
  subnet_nsg_associations = {
    linux = {
      nsg_key   = "linux"
      subnet_id = module.subnet.ids.linux
    }
  }
  tags = var.tags
}

module "public_ip" {
  source = "./modules/public-ip"

  location            = var.location
  resource_group_name = module.resource_group.name
  public_ips = var.enable_public_ip ? {
    linux01 = {
      name = "${var.vm_name}-pip"
    }
  } : {}
  tags = var.tags
}

module "network_interface" {
  source = "./modules/network-interface"

  location            = var.location
  resource_group_name = module.resource_group.name
  network_interfaces = {
    linux01 = {
      name                          = "${var.vm_name}-nic"
      subnet_id                     = module.subnet.ids.linux
      private_ip_address_allocation = "Dynamic"
      public_ip_address_id          = var.enable_public_ip ? module.public_ip.ids["linux01"] : null
    }
  }
  tags = var.tags
}

module "linux_virtual_machine" {
  source = "./modules/linux-virtual-machine"

  location            = var.location
  resource_group_name = module.resource_group.name
  ssh_public_key      = var.ssh_public_key
  virtual_machines    = local.vm
  managed_disk_ids    = {}
  tags                = var.tags
}
