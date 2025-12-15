# General Configuration
variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "resource_prefix" {
  description = "Prefix for all resource names"
  type        = string
  default     = "cloudide"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "japaneast"
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "dev"
    ManagedBy   = "Terraform"
    Project     = "Cloud-IDE"
    Service     = "Development-Environment"
  }
}

# Network Configuration
variable "hub_vnet_address_space" {
  description = "Address space for hub virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "dev_vnet_address_space" {
  description = "Address space for dev virtual network"
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "hub_bastion_subnet_prefix" {
  description = "Address prefix for Azure Bastion subnet in hub"
  type        = string
  default     = "10.0.1.0/26"
}

variable "hub_firewall_subnet_prefix" {
  description = "Address prefix for Azure Firewall subnet in hub"
  type        = string
  default     = "10.0.2.0/26"
}

variable "dev_compute_subnet_prefix" {
  description = "Address prefix for compute subnet in dev vnet"
  type        = string
  default     = "10.1.1.0/24"
}

variable "dev_endpoints_subnet_prefix" {
  description = "Address prefix for private endpoints subnet in dev vnet"
  type        = string
  default     = "10.1.2.0/24"
}

variable "enable_bastion" {
  description = "Enable Azure Bastion for secure VM access"
  type        = bool
  default     = true
}

variable "enable_firewall" {
  description = "Enable Azure Firewall in hub network"
  type        = bool
  default     = false
}

variable "allowed_ssh_source_ips" {
  description = "List of IP addresses allowed to SSH via Bastion"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

# Compute Configuration
variable "dev_vm_count" {
  description = "Number of development VMs to create"
  type        = number
  default     = 1
  
  validation {
    condition     = var.dev_vm_count >= 1 && var.dev_vm_count <= 10
    error_message = "VM count must be between 1 and 10"
  }
}

variable "dev_vm_size" {
  description = "Azure VM size for development machines"
  type        = string
  default     = "Standard_B4ms"
  
  # Options: Standard_B4ms (4 vCPU, 16GB - Burstable), Standard_D4as_v5 (4 vCPU, 16GB), Standard_D8as_v5 (8 vCPU, 32GB)
}

variable "dev_vm_os_type" {
  description = "Operating system for dev VMs (ubuntu or rhel)"
  type        = string
  default     = "ubuntu"
  
  validation {
    condition     = contains(["ubuntu", "rhel"], var.dev_vm_os_type)
    error_message = "OS type must be either 'ubuntu' or 'rhel'"
  }
}

variable "vm_admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_keys" {
  description = "List of SSH public keys for VM access"
  type        = list(string)
  default     = []
  
  # Example: ["ssh-rsa AAAAB3NzaC1yc2E... user@host"]
}

variable "enable_auto_shutdown" {
  description = "Enable automatic VM shutdown"
  type        = bool
  default     = true
}

variable "auto_shutdown_time" {
  description = "Time for automatic VM shutdown (24-hour format, e.g., 1900 for 7 PM)"
  type        = string
  default     = "1900"
}

variable "auto_shutdown_timezone" {
  description = "Timezone for auto-shutdown schedule"
  type        = string
  default     = "Eastern Standard Time"
}

# Storage Configuration
variable "storage_account_tier" {
  description = "Storage account performance tier"
  type        = string
  default     = "Standard"
  
  validation {
    condition     = contains(["Standard", "Premium"], var.storage_account_tier)
    error_message = "Storage tier must be either 'Standard' or 'Premium'"
  }
}

variable "storage_account_replication_type" {
  description = "Storage account replication type"
  type        = string
  default     = "LRS"
  
  validation {
    condition     = contains(["LRS", "ZRS", "GRS"], var.storage_account_replication_type)
    error_message = "Replication type must be LRS, ZRS, or GRS"
  }
}

variable "file_share_quota_gb" {
  description = "Quota for home directories file share in GB"
  type        = number
  default     = 256
  
  validation {
    condition     = var.file_share_quota_gb >= 100 && var.file_share_quota_gb <= 102400
    error_message = "File share quota must be between 100 GB and 100 TB"
  }
}

variable "enable_storage_backup" {
  description = "Enable Azure Backup for file shares"
  type        = bool
  default     = true
}

# Identity Configuration
variable "dev_users_group_name" {
  description = "Name of Entra ID group for dev environment users"
  type        = string
  default     = "sg-dev-environment-users"
}

variable "dev_admins_group_name" {
  description = "Name of Entra ID group for dev environment admins"
  type        = string
  default     = "sg-dev-environment-admins"
}

# Security Configuration
variable "enable_defender_for_servers" {
  description = "Enable Microsoft Defender for Servers"
  type        = bool
  default     = true
}

variable "enable_sentinel" {
  description = "Enable Microsoft Sentinel for SIEM"
  type        = bool
  default     = true
}

variable "enable_firewall" {
  description = "Enable Azure Firewall in hub network"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Number of days to retain logs in Log Analytics"
  type        = number
  default     = 180
  
  validation {
    condition     = var.log_retention_days >= 30 && var.log_retention_days <= 730
    error_message = "Log retention must be between 30 and 730 days"
  }
}
