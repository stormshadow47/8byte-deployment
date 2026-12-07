output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.this.name
}

output "acr_login_server" {
  description = "ACR login server URL"
  value       = module.acr.login_server
}

output "aca_frontend_name" {
  description = "Name of the frontend container app"
  value       = module.aca_frontend.name
}

output "aca_backend_name" {
  description = "Name of the backend container app"
  value       = module.aca_backend.name
}

output "aca_backend_fqdn" {
  description = "FQDN of the backend container app"
  value       = module.aca_backend.latest_revision_fqdn
}

output "aca_frontend_fqdn" {
  description = "FQDN of the frontend container app"
  value       = module.aca_frontend.latest_revision_fqdn
}
