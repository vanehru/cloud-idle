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

variable "dev_rg_id" {
  description = "ID of the dev resource group"
  type        = string
}

variable "hub_rg_id" {
  description = "ID of the hub resource group"
  type        = string
}

variable "enable_defender_for_servers" {
  description = "Enable Microsoft Defender for Servers"
  type        = bool
  default     = true
}

variable "enable_sentinel" {
  description = "Enable Microsoft Sentinel"
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "Number of days to retain logs"
  type        = number
  default     = 90
}

variable "security_contact_email" {
  description = "Email address for security alerts"
  type        = string
  default     = "security@example.com"
}

variable "security_contact_phone" {
  description = "Phone number for security alerts"
  type        = string
  default     = "+1-555-0100"
}

variable "alert_email_address" {
  description = "Email address for monitoring alerts"
  type        = string
  default     = "alerts@example.com"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
