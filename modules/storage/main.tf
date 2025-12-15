# Storage Account for Home Directories
resource "azurerm_storage_account" "main" {
  name                     = "${var.resource_prefix}st${var.random_suffix}"
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.storage_account_tier
  account_replication_type = var.storage_account_replication_type
  account_kind             = var.storage_account_tier == "Premium" ? "FileStorage" : "StorageV2"
  
  # Security settings
  https_traffic_only_enabled      = true
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  
  # Network rules - deny public access by default
  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"]
  }
  
  tags = merge(var.tags, {
    Purpose = "Development Home Directories"
  })
}

# Azure Files Share for Home Directories
resource "azurerm_storage_share" "homes" {
  name                 = "homes"
  storage_account_name = azurerm_storage_account.main.name
  quota                = var.file_share_quota_gb
  enabled_protocol     = "SMB"
  
  metadata = {
    environment = var.environment
    purpose     = "user-home-directories"
  }
}

# Azure Files Share for Shared Projects
resource "azurerm_storage_share" "projects" {
  name                 = "projects"
  storage_account_name = azurerm_storage_account.main.name
  quota                = var.file_share_quota_gb
  enabled_protocol     = "SMB"
  
  metadata = {
    environment = var.environment
    purpose     = "shared-project-repositories"
  }
}

# Private Endpoint for Storage Account
resource "azurerm_private_endpoint" "storage" {
  name                = "${var.resource_prefix}-pe-storage-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id
  
  private_service_connection {
    name                           = "storage-privateserviceconnection"
    private_connection_resource_id = azurerm_storage_account.main.id
    is_manual_connection           = false
    subresource_names              = ["file"]
  }
  
  private_dns_zone_group {
    name                 = "storage-dns-zone-group"
    private_dns_zone_ids = [var.private_dns_zone_file_id]
  }
  
  tags = var.tags
}

# Recovery Services Vault for Backups (if enabled)
resource "azurerm_recovery_services_vault" "main" {
  count = var.enable_backup ? 1 : 0
  
  name                = "${var.resource_prefix}-rsv-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  
  soft_delete_enabled = true
  
  tags = var.tags
}

# Backup Policy for File Shares
resource "azurerm_backup_policy_file_share" "main" {
  count = var.enable_backup ? 1 : 0
  
  name                = "${var.resource_prefix}-backup-policy-${var.environment}"
  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.main[0].name
  
  timezone = "UTC"
  
  backup {
    frequency = "Daily"
    time      = "23:00"
  }
  
  retention_daily {
    count = 30
  }
  
  retention_weekly {
    count    = 12
    weekdays = ["Sunday"]
  }
  
  retention_monthly {
    count    = 12
    weekdays = ["Sunday"]
    weeks    = ["First"]
  }
}

# Backup Container for Storage Account
resource "azurerm_backup_container_storage_account" "main" {
  count = var.enable_backup ? 1 : 0
  
  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.main[0].name
  storage_account_id  = azurerm_storage_account.main.id
}

# Backup Protected File Share - Homes
resource "azurerm_backup_protected_file_share" "homes" {
  count = var.enable_backup ? 1 : 0
  
  resource_group_name       = var.resource_group_name
  recovery_vault_name       = azurerm_recovery_services_vault.main[0].name
  source_storage_account_id = azurerm_storage_account.main.id
  source_file_share_name    = azurerm_storage_share.homes.name
  backup_policy_id          = azurerm_backup_policy_file_share.main[0].id
  
  depends_on = [azurerm_backup_container_storage_account.main]
}

# Backup Protected File Share - Projects
resource "azurerm_backup_protected_file_share" "projects" {
  count = var.enable_backup ? 1 : 0
  
  resource_group_name       = var.resource_group_name
  recovery_vault_name       = azurerm_recovery_services_vault.main[0].name
  source_storage_account_id = azurerm_storage_account.main.id
  source_file_share_name    = azurerm_storage_share.projects.name
  backup_policy_id          = azurerm_backup_policy_file_share.main[0].id
  
  depends_on = [azurerm_backup_container_storage_account.main]
}
