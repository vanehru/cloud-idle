variable "environment" {
  description = "Environment name"
  type        = string
}

variable "resource_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet for VMs"
  type        = string
}

variable "vm_count" {
  description = "Number of VMs to create"
  type        = number
  default     = 1
}

variable "vm_size" {
  description = "Azure VM size"
  type        = string
  default     = "Standard_D8as_v5"
}

variable "vm_os_type" {
  description = "Operating system type (ubuntu or rhel)"
  type        = string
  default     = "ubuntu"
}

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_keys" {
  description = "List of SSH public keys"
  type        = list(string)
  default     = []
}

variable "storage_account_name" {
  description = "Name of the storage account for file shares"
  type        = string
}

variable "file_share_name" {
  description = "Name of the file share for home directories"
  type        = string
}

variable "enable_auto_shutdown" {
  description = "Enable automatic VM shutdown"
  type        = bool
  default     = true
}

variable "auto_shutdown_time" {
  description = "Time for automatic VM shutdown (24-hour format)"
  type        = string
  default     = "1900"
}

variable "auto_shutdown_timezone" {
  description = "Timezone for auto-shutdown"
  type        = string
  default     = "UTC"
}

variable "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace"
  type        = string
}

variable "dev_users_group_id" {
  description = "Object ID of the dev users Entra ID group"
  type        = string
}

variable "dev_admins_group_id" {
  description = "Object ID of the dev admins Entra ID group"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
