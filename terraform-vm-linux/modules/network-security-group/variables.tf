variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "network_security_groups" {
  type = map(object({
    name = string
    rules = map(object({
      priority                   = number
      access                     = string
      protocol                   = string
      destination_port_range     = string
      source_address_prefix      = optional(string)
      source_address_prefixes    = optional(list(string), [])
      destination_address_prefix = optional(string, "*")
      description                = optional(string, "")
    }))
  }))

  validation {
    condition = alltrue([
      for nsg in values(var.network_security_groups) : alltrue([
        for rule in values(nsg.rules) : rule.destination_port_range == "*" || can(regex("^(0|[1-9][0-9]{0,4})(-(0|[1-9][0-9]{0,4}))?$", rule.destination_port_range))
      ])
    ])
    error_message = "destination_port_range must be '*', an integer, or an integer range from 0 to 65535. CIDRs must be source address prefixes."
  }
}

variable "subnet_nsg_associations" {
  type = map(object({
    nsg_key   = string
    subnet_id = string
  }))
  default = {}
}
