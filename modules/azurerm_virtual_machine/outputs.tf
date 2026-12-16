output "nic_ids" {
  description = "Map of network interface resource IDs keyed by VM key."
  value       = { for k, v in azurerm_network_interface.nic : k => v.id }
}

output "nic_ip_configurations" {
  description = "Map of primary IP configuration names for each VM network interface."
  value       = { for k, v in azurerm_network_interface.nic : k => v.ip_configuration[0].name }
}

output "public_ip_addresses" {
  description = "Map of allocated public IP addresses keyed by VM key."
  value       = { for k, v in azurerm_public_ip.public_ip : k => v.ip_address }
}

output "network_security_group_ids" {
  description = "Map of network security group IDs associated with VM NICs."
  value       = { for k, v in azurerm_network_security_group.nsg : k => v.id }
}
