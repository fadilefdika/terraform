output "resource_group_name" {
  value = module.azure_lab.resource_group_name
}

output "staging_public_ip" {
  value = module.azure_lab.staging_public_ip
}

output "staging_private_ip" {
  value = module.azure_lab.staging_private_ip
}

output "prod_public_ip" {
  value = module.azure_lab.prod_public_ip
}

output "prod_private_ip" {
  value = module.azure_lab.prod_private_ip
}

output "ssh_staging_command" {
  value = module.azure_lab.ssh_staging_command
}

output "ssh_prod_command" {
  value = module.azure_lab.ssh_prod_command
}
