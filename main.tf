terraform {
  required_version = ">= 1.5.0"
  
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.47"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.5"
    }
  }

  # Uncomment for remote state storage
  # backend "azurerm" {
  #   resource_group_name  = "rg-terraform-state"
  #   storage_account_name = "sttfstate"
  #   container_name       = "tfstate"
  #   key                  = "dev-environment.tfstate"
  # }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }

    virtual_machine {
      delete_os_disk_on_deletion     = true
      graceful_shutdown              = false
      skip_shutdown_and_force_delete = false
    }
  }
}

provider "azuread" {}

# Random suffix for unique resource names
resource "random_string" "suffix" {
  length  = 6
  special = false
  upper   = false
}

# Resource Groups
resource "azurerm_resource_group" "hub" {
  name     = "${var.resource_prefix}-hub-${var.environment}"
  location = var.location
  
  tags = merge(var.common_tags, {
    Purpose = "Hub Network Resources"
  })
}

resource "azurerm_resource_group" "dev" {
  name     = "${var.resource_prefix}-dev-${var.environment}"
  location = var.location
  
  tags = merge(var.common_tags, {
    Purpose = "Development Environment"
  })
}

resource "azurerm_resource_group" "security" {
  name     = "${var.resource_prefix}-security-${var.environment}"
  location = var.location
  
  tags = merge(var.common_tags, {
    Purpose = "Security and Monitoring"
  })
}

# Identity Module - Entra ID Groups and RBAC
module "identity" {
  source = "./modules/identity"
  
  environment       = var.environment
  resource_prefix   = var.resource_prefix
  dev_rg_id        = azurerm_resource_group.dev.id
  subscription_id  = data.azurerm_client_config.current.subscription_id
  
  dev_users_group_name   = var.dev_users_group_name
  dev_admins_group_name  = var.dev_admins_group_name
  
  tags = var.common_tags
}

# Network Module - Hub-Spoke Topology
module "network" {
  source = "./modules/network"
  
  environment     = var.environment
  resource_prefix = var.resource_prefix
  location        = var.location
  
  hub_rg_name = azurerm_resource_group.hub.name
  dev_rg_name = azurerm_resource_group.dev.name
  
  hub_vnet_address_space = var.hub_vnet_address_space
  dev_vnet_address_space = var.dev_vnet_address_space
  
  hub_bastion_subnet_prefix    = var.hub_bastion_subnet_prefix
  hub_firewall_subnet_prefix   = var.hub_firewall_subnet_prefix
  dev_compute_subnet_prefix    = var.dev_compute_subnet_prefix
  dev_endpoints_subnet_prefix  = var.dev_endpoints_subnet_prefix
  
  enable_bastion  = var.enable_bastion
  enable_firewall = var.enable_firewall
  
  allowed_ssh_source_ips = var.allowed_ssh_source_ips
  
  tags = var.common_tags
}

# Storage Module - Azure Files for Home Directories
module "storage" {
  source = "./modules/storage"
  
  environment     = var.environment
  resource_prefix = var.resource_prefix
  location        = var.location
  random_suffix   = random_string.suffix.result
  
  resource_group_name = azurerm_resource_group.dev.name
  
  storage_account_tier             = var.storage_account_tier
  storage_account_replication_type = var.storage_account_replication_type
  
  file_share_quota_gb = var.file_share_quota_gb
  
  private_endpoint_subnet_id = module.network.dev_endpoints_subnet_id
  vnet_id                   = module.network.dev_vnet_id
  private_dns_zone_file_id  = module.network.private_dns_zone_file_id
  
  enable_backup = var.enable_storage_backup
  
  tags = var.common_tags
  
  depends_on = [module.network]
}

# Compute Module - Development VMs
module "compute" {
  source = "./modules/compute"
  
  environment     = var.environment
  resource_prefix = var.resource_prefix
  location        = var.location
  
  resource_group_name = azurerm_resource_group.dev.name
  subnet_id          = module.network.dev_compute_subnet_id
  
  vm_count     = var.dev_vm_count
  vm_size      = var.dev_vm_size
  vm_os_type   = var.dev_vm_os_type
  admin_username = var.vm_admin_username
  
  ssh_public_keys = var.ssh_public_keys
  
  storage_account_name = module.storage.storage_account_name
  file_share_name     = module.storage.home_share_name
  
  enable_auto_shutdown      = var.enable_auto_shutdown
  auto_shutdown_time        = var.auto_shutdown_time
  auto_shutdown_timezone    = var.auto_shutdown_timezone
  
  log_analytics_workspace_id = module.security.log_analytics_workspace_id
  
  dev_users_group_id  = module.identity.dev_users_group_id
  dev_admins_group_id = module.identity.dev_admins_group_id
  
  tags = var.common_tags
  
  depends_on = [module.network, module.storage, module.identity]
}

# Security Module - Monitoring and Compliance
module "security" {
  source = "./modules/security"
  
  environment     = var.environment
  resource_prefix = var.resource_prefix
  location        = var.location
  
  resource_group_name = azurerm_resource_group.security.name
  
  dev_rg_id  = azurerm_resource_group.dev.id
  hub_rg_id  = azurerm_resource_group.hub.id
  
  enable_defender_for_servers = var.enable_defender_for_servers
  enable_sentinel            = var.enable_sentinel
  
  log_retention_days = var.log_retention_days
  
  tags = var.common_tags
}

# Data sources
data "azurerm_client_config" "current" {}
