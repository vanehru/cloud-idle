variable "environment" {
  description = "Environment name"
  type        = string
}

variable "resource_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "dev_rg_id" {
  description = "ID of the dev resource group"
  type        = string
}

variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
}

variable "dev_users_group_name" {
  description = "Name of the Entra ID group for dev users"
  type        = string
}

variable "dev_admins_group_name" {
  description = "Name of the Entra ID group for dev admins"
  type        = string
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
