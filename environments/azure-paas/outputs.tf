output "resource_group_name" {
  value = module.azure_paas.resource_group_name
}

output "storage_account_name" {
  value = module.azure_paas.storage_account_name
}

output "static_website_url" {
  value = module.azure_paas.static_website_url
}

output "container_app_fqdn" {
  value = module.azure_paas.container_app_fqdn
}

output "log_analytics_workspace_id" {
  value = module.azure_paas.log_analytics_workspace_id
}
