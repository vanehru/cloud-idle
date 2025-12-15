# Network Interface for each VM
resource "azurerm_network_interface" "main" {
  count = var.vm_count
  
  name                = "${var.resource_prefix}-nic-vm${count.index + 1}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  
  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
  
  tags = var.tags
}

# Managed Identity for VMs
resource "azurerm_user_assigned_identity" "vm" {
  count = var.vm_count
  
  name                = "${var.resource_prefix}-id-vm${count.index + 1}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  
  tags = var.tags
}

# Cloud-init configuration for VM setup
data "cloudinit_config" "vm_config" {
  count = var.vm_count
  
  gzip          = true
  base64_encode = true
  
  part {
    content_type = "text/cloud-config"
    content = templatefile("${path.module}/cloud-init.yaml", {
      storage_account_name = var.storage_account_name
      file_share_name      = var.file_share_name
      vm_hostname          = "${var.resource_prefix}-vm${count.index + 1}-${var.environment}"
    })
  }
}

# Linux Virtual Machines
resource "azurerm_linux_virtual_machine" "main" {
  count = var.vm_count
  
  name                = "${var.resource_prefix}-vm${count.index + 1}-${var.environment}"
  location            = var.location
  resource_group_name = var.resource_group_name
  size                = var.vm_size

  priority            = "Spot"                     # Use Spot VM for cost savings
  eviction_policy     = "Deallocate"               # Deallocate (not delete) on eviction
  max_bid_price       = -1                          # Use current price (optional, -1 means pay up to on-demand)

  # Ensure all important data is written to Azure Files/Storage before eviction.
  # The VM is stateless; on eviction, a new VM will mount the same storage and continue.
  
  admin_username                  = var.admin_username
  disable_password_authentication = true
  
  network_interface_ids = [
    azurerm_network_interface.main[count.index].id
  ]
  
  # OS Disk configuration
  os_disk {
    name                 = "${var.resource_prefix}-osdisk-vm${count.index + 1}-${var.environment}"
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = 128
  }
  
  # Image selection based on OS type
  source_image_reference {
    publisher = var.vm_os_type == "ubuntu" ? "Canonical" : "RedHat"
    offer     = var.vm_os_type == "ubuntu" ? "0001-com-ubuntu-server-jammy" : "RHEL"
    sku       = var.vm_os_type == "ubuntu" ? "22_04-lts-gen2" : "9-lvm-gen2"
    version   = "latest"
  }
  
  # SSH Keys
  dynamic "admin_ssh_key" {
    for_each = var.ssh_public_keys
    content {
      username   = var.admin_username
      public_key = admin_ssh_key.value
    }
  }
  
  # Managed Identity
  identity {
    type = "SystemAssigned, UserAssigned"
    identity_ids = [
      azurerm_user_assigned_identity.vm[count.index].id
    ]
  }
  
  # Cloud-init custom data
  custom_data = data.cloudinit_config.vm_config[count.index].rendered
  
  # Boot diagnostics
  boot_diagnostics {
    storage_account_uri = null  # Uses managed storage account
  }
  
  tags = merge(var.tags, {
    VMNumber = count.index + 1
    Purpose  = "Development"
  })
}

# VM Extension - Azure Monitor Agent
resource "azurerm_virtual_machine_extension" "monitor_agent" {
  count = var.vm_count
  
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.main[count.index].id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.25"
  auto_upgrade_minor_version = true
  
  tags = var.tags
}

# VM Extension - Entra ID Login
resource "azurerm_virtual_machine_extension" "aad_login" {
  count = var.vm_count
  
  name                       = "AADSSHLoginForLinux"
  virtual_machine_id         = azurerm_linux_virtual_machine.main[count.index].id
  publisher                  = "Microsoft.Azure.ActiveDirectory"
  type                       = "AADSSHLoginForLinux"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  
  tags = var.tags
}

# Data Collection Rule Association for Log Analytics
resource "azurerm_monitor_data_collection_rule_association" "vm" {
  count = var.vm_count
  
  name                    = "dcr-association-vm${count.index + 1}"
  target_resource_id      = azurerm_linux_virtual_machine.main[count.index].id
  data_collection_rule_id = var.log_analytics_workspace_id
  
  depends_on = [azurerm_virtual_machine_extension.monitor_agent]
}

# Auto-shutdown schedule for VMs
resource "azurerm_dev_test_global_vm_shutdown_schedule" "main" {
  count = var.enable_auto_shutdown ? var.vm_count : 0
  
  virtual_machine_id = azurerm_linux_virtual_machine.main[count.index].id
  location           = var.location
  enabled            = true
  
  daily_recurrence_time = var.auto_shutdown_time
  timezone              = var.auto_shutdown_timezone
  
  notification_settings {
    enabled = false
  }
  
  tags = var.tags
}

# Role Assignment - Storage File Data SMB Share Contributor for VM Identity
resource "azurerm_role_assignment" "vm_storage_contributor" {
  count = var.vm_count
  
  scope                = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${var.resource_group_name}/providers/Microsoft.Storage/storageAccounts/${var.storage_account_name}"
  role_definition_name = "Storage File Data SMB Share Contributor"
  principal_id         = azurerm_linux_virtual_machine.main[count.index].identity[0].principal_id
}

# Data source for current Azure configuration
data "azurerm_client_config" "current" {}
