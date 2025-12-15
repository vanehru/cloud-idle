# Data source for current Azure AD configuration
data "azuread_client_config" "current" {}

# Entra ID Group for Dev Environment Users
resource "azuread_group" "dev_users" {
  display_name     = var.dev_users_group_name
  description      = "Users with access to the development environment"
  security_enabled = true
  
  owners = [data.azuread_client_config.current.object_id]
}

# Entra ID Group for Dev Environment Admins
resource "azuread_group" "dev_admins" {
  display_name     = var.dev_admins_group_name
  description      = "Administrators of the development environment"
  security_enabled = true
  
  owners = [data.azuread_client_config.current.object_id]
}

# Role Assignment - Virtual Machine User Login for Dev Users
resource "azurerm_role_assignment" "vm_user_login" {
  scope                = var.dev_rg_id
  role_definition_name = "Virtual Machine User Login"
  principal_id         = azuread_group.dev_users.object_id
}

# Role Assignment - Virtual Machine Administrator Login for Dev Admins
resource "azurerm_role_assignment" "vm_admin_login" {
  scope                = var.dev_rg_id
  role_definition_name = "Virtual Machine Administrator Login"
  principal_id         = azuread_group.dev_admins.object_id
}

# Role Assignment - Reader for Dev Users on Resource Group
resource "azurerm_role_assignment" "reader_users" {
  scope                = var.dev_rg_id
  role_definition_name = "Reader"
  principal_id         = azuread_group.dev_users.object_id
}

# Role Assignment - Contributor for Dev Admins on Resource Group
resource "azurerm_role_assignment" "contributor_admins" {
  scope                = var.dev_rg_id
  role_definition_name = "Contributor"
  principal_id         = azuread_group.dev_admins.object_id
}
