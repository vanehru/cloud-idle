output "storage_account_id" {
  description = "ID of the storage account"
  value       = azurerm_storage_account.main.id
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.main.name
}

output "storage_account_primary_access_key" {
  description = "Primary access key for the storage account"
  value       = azurerm_storage_account.main.primary_access_key
  sensitive   = true
}

output "home_share_name" {
  description = "Name of the home directories file share"
  value       = azurerm_storage_share.homes.name
}

output "home_share_url" {
  description = "URL of the home directories file share"
  value       = azurerm_storage_share.homes.url
}

output "projects_share_name" {
  description = "Name of the projects file share"
  value       = azurerm_storage_share.projects.name
}

output "projects_share_url" {
  description = "URL of the projects file share"
  value       = azurerm_storage_share.projects.url
}

output "private_endpoint_id" {
  description = "ID of the storage private endpoint"
  value       = azurerm_private_endpoint.storage.id
}

output "recovery_vault_id" {
  description = "ID of the recovery services vault"
  value       = var.enable_backup ? azurerm_recovery_services_vault.main[0].id : null
}

output "recovery_vault_name" {
  description = "Name of the recovery services vault"
  value       = var.enable_backup ? azurerm_recovery_services_vault.main[0].name : null
}
