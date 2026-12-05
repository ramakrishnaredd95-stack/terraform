resource "azurerm_network_security_group" "this" {
  for_each = var.network_security_groups

  name                = each.value.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  dynamic "security_rule" {
    for_each = each.value.rules
    content {
      name      = security_rule.key
      priority  = security_rule.value.priority
      direction = "Inbound"
      access    = security_rule.value.access
      protocol  = security_rule.value.protocol
      # Port fields accept "*", a single integer, or an integer range.
      # CIDR blocks belong in source address fields, not source_port_range.
      source_port_range          = "*"
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = try(security_rule.value.source_address_prefix, null)
      source_address_prefixes    = length(security_rule.value.source_address_prefixes) > 0 ? security_rule.value.source_address_prefixes : null
      destination_address_prefix = security_rule.value.destination_address_prefix
      description                = security_rule.value.description
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = var.subnet_nsg_associations

  subnet_id                 = each.value.subnet_id
  network_security_group_id = azurerm_network_security_group.this[each.value.nsg_key].id
}
