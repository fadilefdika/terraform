output "resource_group_name" {
  description = "Name of the created Azure Resource Group."
  value       = azurerm_resource_group.this.name
}

output "staging_public_ip" {
  description = "Public IP address of the staging VM."
  value       = azurerm_public_ip.staging.ip_address
}

output "staging_private_ip" {
  description = "Private IP address of the staging VM."
  value       = azurerm_network_interface.staging.private_ip_address
}

output "prod_public_ip" {
  description = "Public IP address of the production VM."
  value       = azurerm_public_ip.prod.ip_address
}

output "prod_private_ip" {
  description = "Private IP address of the production VM."
  value       = azurerm_network_interface.prod.private_ip_address
}

output "ssh_staging_command" {
  description = "Quick SSH command to connect to the staging VM."
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.staging.ip_address}"
}

output "ssh_prod_command" {
  description = "Quick SSH command to connect to the production VM."
  value       = "ssh ${var.admin_username}@${azurerm_public_ip.prod.ip_address}"
}
