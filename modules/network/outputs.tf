output "hub_vnet_id" {
  description = "ID of the hub virtual network"
  value       = azurerm_virtual_network.hub.id
}

output "hub_vnet_name" {
  description = "Name of the hub virtual network"
  value       = azurerm_virtual_network.hub.name
}

output "dev_vnet_id" {
  description = "ID of the dev virtual network"
  value       = azurerm_virtual_network.dev.id
}

output "dev_vnet_name" {
  description = "Name of the dev virtual network"
  value       = azurerm_virtual_network.dev.name
}

output "dev_compute_subnet_id" {
  description = "ID of the dev compute subnet"
  value       = azurerm_subnet.dev_compute.id
}

output "dev_endpoints_subnet_id" {
  description = "ID of the dev private endpoints subnet"
  value       = azurerm_subnet.dev_endpoints.id
}

output "bastion_host_id" {
  description = "ID of the Azure Bastion host"
  value       = var.enable_bastion ? azurerm_bastion_host.main[0].id : null
}

output "bastion_dns_name" {
  description = "DNS name of the Azure Bastion host"
  value       = var.enable_bastion ? azurerm_bastion_host.main[0].dns_name : null
}

output "private_dns_zone_file_id" {
  description = "ID of the private DNS zone for Azure Files"
  value       = azurerm_private_dns_zone.file.id
}

output "private_dns_zone_file_name" {
  description = "Name of the private DNS zone for Azure Files"
  value       = azurerm_private_dns_zone.file.name
}

output "compute_nsg_id" {
  description = "ID of the compute subnet NSG"
  value       = azurerm_network_security_group.dev_compute.id
}

output "endpoints_nsg_id" {
  description = "ID of the endpoints subnet NSG"
  value       = azurerm_network_security_group.dev_endpoints.id
}
