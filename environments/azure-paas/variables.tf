variable "resource_group_name" {
  description = "Azure Resource Group name for Modul B."
  type        = string
  default     = "rg-porto-azure-paas"
}

variable "location" {
  description = "Azure region (pastikan mendukung Azure Container Apps, misal southeastasia)."
  type        = string
  default     = "southeastasia"
}

variable "container_image" {
  description = "Docker image untuk Azure Container App."
  type        = string
  default     = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
}

variable "min_replicas" {
  description = "Minimum replicas (0 = scale-to-zero)."
  type        = number
  default     = 0
}

variable "max_replicas" {
  description = "Maximum replicas untuk KEDA auto-scaling."
  type        = number
  default     = 3
}
