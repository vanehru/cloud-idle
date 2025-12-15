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

variable "hub_rg_name" {
  description = "Name of the hub resource group"
  type        = string
}

variable "dev_rg_name" {
  description = "Name of the dev resource group"
  type        = string
}

variable "hub_vnet_address_space" {
  description = "Address space for hub virtual network"
  type        = list(string)
}

variable "dev_vnet_address_space" {
  description = "Address space for dev virtual network"
  type        = list(string)
}

variable "hub_bastion_subnet_prefix" {
  description = "Address prefix for Azure Bastion subnet"
  type        = string
}

variable "hub_firewall_subnet_prefix" {
  description = "Address prefix for Azure Firewall subnet"
  type        = string
}

variable "dev_compute_subnet_prefix" {
  description = "Address prefix for compute subnet"
  type        = string
}

variable "dev_endpoints_subnet_prefix" {
  description = "Address prefix for private endpoints subnet"
  type        = string
}

variable "enable_bastion" {
  description = "Enable Azure Bastion"
  type        = bool
  default     = true
}

variable "enable_firewall" {
  description = "Enable Azure Firewall"
  type        = bool
  default     = false
}

variable "allowed_ssh_source_ips" {
  description = "List of allowed source IPs for SSH"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
