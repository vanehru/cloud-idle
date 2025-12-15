variable "vmss_name" {
  description = "Name of the VMSS"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "vm_size" {
  description = "VM size for scale set"
  type        = string
}

variable "instance_count" {
  description = "Initial number of instances"
  type        = number
  default     = 1
}

variable "min_instances" {
  description = "Minimum number of instances"
  type        = number
  default     = 1
}

variable "max_instances" {
  description = "Maximum number of instances"
  type        = number
  default     = 5
}

variable "admin_username" {
  description = "Admin username for VMs"
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key for admin user"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for VMSS"
  type        = string
}

variable "storage_account_name" {
  description = "Azure Storage Account name for mounting"
  type        = string
}

variable "file_share_name" {
  description = "Azure File Share name for mounting"
  type        = string
}

variable "image_publisher" {
  description = "Image publisher (e.g., Canonical)"
  type        = string
  default     = "Canonical"
}

variable "image_offer" {
  description = "Image offer (e.g., 0001-com-ubuntu-server-jammy)"
  type        = string
  default     = "0001-com-ubuntu-server-jammy"
}

variable "image_sku" {
  description = "Image SKU (e.g., 22_04-lts-gen2)"
  type        = string
  default     = "22_04-lts-gen2"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
