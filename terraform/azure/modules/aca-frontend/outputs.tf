output "id" {
  description = "ID of the container app"
  value       = azurerm_container_app.this.id
}

output "name" {
  description = "Name of the container app"
  value       = azurerm_container_app.this.name
}

output "latest_revision_fqdn" {
  description = "FQDN of the latest revision"
  value       = azurerm_container_app.this.latest_revision_fqdn
}

output "identity_id" {
  description = "ID of the managed identity"
  value       = azurerm_user_assigned_identity.this.id
}

output "identity_principal_id" {
  description = "Principal ID (GUID) of the managed identity"
  value       = azurerm_user_assigned_identity.this.principal_id
}
