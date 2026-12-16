output "nic_ids" {
  value = { for k, v in azurerm_network_interface.nic : k => v.id }
}
output "nic_ip_configurations" {
  value = { for k, v in azurerm_network_interface.nic : k => v.ip_configuration[0].name }
}

output "public_ip_addresses" {
  value = { for k, v in azurerm_public_ip.public_ip : k => v.ip_address }
}

output "network_security_group_ids" {
  value = { for k, v in azurerm_network_security_group.nsg : k => v.id }
}
