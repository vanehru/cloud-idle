# Network Outputs
output "hub_vnet_id" {
  description = "ID of the hub virtual network"
  value       = module.network.hub_vnet_id
}

output "dev_vnet_id" {
  description = "ID of the dev virtual network"
  value       = module.network.dev_vnet_id
}

output "bastion_host_id" {
  description = "ID of the Azure Bastion host"
  value       = module.network.bastion_host_id
}

output "bastion_dns_name" {
  description = "DNS name of the Azure Bastion host"
  value       = module.network.bastion_dns_name
}

# Compute Outputs
output "dev_vm_ids" {
  description = "IDs of development VMs"
  value       = module.compute.vm_ids
}

output "dev_vm_names" {
  description = "Names of development VMs"
  value       = module.compute.vm_names
}

output "dev_vm_private_ips" {
  description = "Private IP addresses of development VMs"
  value       = module.compute.vm_private_ips
}

output "dev_vm_identities" {
  description = "Managed identity principal IDs of development VMs"
  value       = module.compute.vm_identity_principal_ids
  sensitive   = true
}

# Storage Outputs
output "storage_account_name" {
  description = "Name of the storage account for home directories"
  value       = module.storage.storage_account_name
}

output "storage_account_id" {
  description = "ID of the storage account"
  value       = module.storage.storage_account_id
}

output "home_share_name" {
  description = "Name of the Azure Files share for home directories"
  value       = module.storage.home_share_name
}

output "home_share_url" {
  description = "URL of the home directories file share"
  value       = module.storage.home_share_url
}

# Identity Outputs
output "dev_users_group_id" {
  description = "Object ID of the dev users Entra ID group"
  value       = module.identity.dev_users_group_id
}

output "dev_admins_group_id" {
  description = "Object ID of the dev admins Entra ID group"
  value       = module.identity.dev_admins_group_id
}

output "dev_users_group_name" {
  description = "Name of the dev users Entra ID group"
  value       = module.identity.dev_users_group_name
}

output "dev_admins_group_name" {
  description = "Name of the dev admins Entra ID group"
  value       = module.identity.dev_admins_group_name
}

# Security Outputs
output "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace"
  value       = module.security.log_analytics_workspace_id
}

output "log_analytics_workspace_name" {
  description = "Name of the Log Analytics workspace"
  value       = module.security.log_analytics_workspace_name
}

output "log_analytics_workspace_key" {
  description = "Primary shared key for Log Analytics workspace"
  value       = module.security.log_analytics_workspace_key
  sensitive   = true
}

# Resource Group Outputs
output "hub_resource_group_name" {
  description = "Name of the hub resource group"
  value       = azurerm_resource_group.hub.name
}

output "dev_resource_group_name" {
  description = "Name of the dev resource group"
  value       = azurerm_resource_group.dev.name
}

output "security_resource_group_name" {
  description = "Name of the security resource group"
  value       = azurerm_resource_group.security.name
}

# Connection Information
output "connection_instructions" {
  description = "Instructions for connecting to the development environment"
  value = <<-EOT
    
    ========================================
    Development Environment Connection Info
    ========================================
    
    1. Azure Bastion SSH Access:
       - Navigate to Azure Portal
       - Go to Virtual Machines > ${join(", ", module.compute.vm_names)}
       - Click "Connect" > "Bastion"
       - Use username: ${var.vm_admin_username}
       - Authenticate with SSH key or Entra ID
    
    2. VS Code Remote Tunnels:
       - SSH into VM via Bastion
       - Install VS Code CLI: curl -Lk 'https://code.visualstudio.com/sha/download?build=stable&os=cli-alpine-x64' --output vscode_cli.tar.gz
       - Extract and run: ./code tunnel
       - Follow instructions to authenticate
       - Connect from local VS Code using Remote - Tunnels extension
    
    3. Azure Files Mount (on VM):
       - Storage Account: ${module.storage.storage_account_name}
       - File Share: ${module.storage.home_share_name}
       - Mount command will be configured via cloud-init
    
    4. Entra ID Groups:
       - Users Group: ${module.identity.dev_users_group_name}
       - Admins Group: ${module.identity.dev_admins_group_name}
       - Add users to these groups in Azure Portal
    
    5. Monitoring:
       - Log Analytics: ${module.security.log_analytics_workspace_name}
       - View logs in Azure Portal > Log Analytics Workspaces
    
    ========================================
  EOT
}

# Summary Output
output "deployment_summary" {
  description = "Summary of deployed resources"
  value = {
    environment          = var.environment
    location            = var.location
    hub_resource_group  = azurerm_resource_group.hub.name
    dev_resource_group  = azurerm_resource_group.dev.name
    vm_count            = var.dev_vm_count
    vm_size             = var.dev_vm_size
    vm_os               = var.dev_vm_os_type
    storage_tier        = var.storage_account_tier
    bastion_enabled     = var.enable_bastion
    auto_shutdown       = var.enable_auto_shutdown
    defender_enabled    = var.enable_defender_for_servers
  }
}
