module "azure_paas" {
  source = "../../modules/azure-paas"

  resource_group_name = var.resource_group_name
  location            = var.location
  container_image     = var.container_image
  min_replicas        = var.min_replicas
  max_replicas        = var.max_replicas
}
