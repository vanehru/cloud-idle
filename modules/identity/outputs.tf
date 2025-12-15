output "dev_users_group_id" {
  description = "Object ID of the dev users Entra ID group"
  value       = azuread_group.dev_users.object_id
}

output "dev_users_group_name" {
  description = "Name of the dev users Entra ID group"
  value       = azuread_group.dev_users.display_name
}

output "dev_admins_group_id" {
  description = "Object ID of the dev admins Entra ID group"
  value       = azuread_group.dev_admins.object_id
}

output "dev_admins_group_name" {
  description = "Name of the dev admins Entra ID group"
  value       = azuread_group.dev_admins.display_name
}
