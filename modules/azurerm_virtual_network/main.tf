# kics-scan disable=b4cc2c52-34a6-4b43-b57c-4bdeb4514a5a
resource "azurerm_virtual_network" "vnets" {
  for_each            = var.vnets
  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  address_space       = each.value.address_space
}
