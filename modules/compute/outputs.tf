output "vm_ids" {
  description = "IDs of the virtual machines"
  value       = azurerm_linux_virtual_machine.main[*].id
}

output "vm_names" {
  description = "Names of the virtual machines"
  value       = azurerm_linux_virtual_machine.main[*].name
}

output "vm_private_ips" {
  description = "Private IP addresses of the virtual machines"
  value       = azurerm_network_interface.main[*].private_ip_address
}

output "vm_identity_principal_ids" {
  description = "Principal IDs of the VM managed identities"
  value       = azurerm_linux_virtual_machine.main[*].identity[0].principal_id
}

output "network_interface_ids" {
  description = "IDs of the network interfaces"
  value       = azurerm_network_interface.main[*].id
}
