module "azure_lab" {
  source = "../../modules/azure"

  resource_group_name = var.resource_group_name
  location            = var.location
  staging_vm_size     = var.staging_vm_size
  prod_vm_size        = var.prod_vm_size
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  allowed_ssh_cidr    = var.allowed_ssh_cidr
}
