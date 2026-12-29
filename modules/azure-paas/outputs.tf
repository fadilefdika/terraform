output "resource_group_name" {
  description = "Resource group containing Modul B resources."
  value       = azurerm_resource_group.this.name
}

output "storage_account_name" {
  description = "Storage Account name hosting the $web static website."
  value       = azurerm_storage_account.static_web.name
}

output "static_website_url" {
  description = "Public HTTPS endpoint for the Static Website."
  value       = azurerm_storage_account.static_web.primary_web_endpoint
}

output "container_app_fqdn" {
  description = "Public HTTPS FQDN for the Azure Container App."
  value       = "https://${azurerm_container_app.this.ingress[0].fqdn}"
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics Workspace."
  value       = azurerm_log_analytics_workspace.this.id
}
