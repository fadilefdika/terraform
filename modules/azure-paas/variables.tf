variable "resource_group_name" {
  description = "Name of the Azure Resource Group for Modul B (PaaS & Serverless lab)."
  type        = string
  default     = "rg-porto-azure-paas"
}

variable "location" {
  description = "Azure region for all resources (e.g., indonesiacentral, eastasia)."
  type        = string
  default     = "indonesiacentral"
}

variable "storage_account_prefix" {
  description = "Lowercase alphanumeric prefix for the Static Website Storage Account."
  type        = string
  default     = "stportoweb"
}

variable "log_analytics_name" {
  description = "Name of the Azure Log Analytics Workspace."
  type        = string
  default     = "law-porto-paas"
}

variable "container_app_env_name" {
  description = "Name of the Azure Container Apps Environment."
  type        = string
  default     = "cae-porto-paas"
}

variable "container_app_name" {
  description = "Name of the Azure Container App."
  type        = string
  default     = "ca-porto-api"
}

variable "container_image" {
  description = "Container image to deploy in Azure Container Apps."
  type        = string
  default     = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
}

variable "container_port" {
  description = "Target port exposed by the container."
  type        = number
  default     = 80
}

variable "min_replicas" {
  description = "Minimum replicas (0 enables scale-to-zero when idle)."
  type        = number
  default     = 0
}

variable "max_replicas" {
  description = "Maximum replicas for KEDA HTTP auto-scaling."
  type        = number
  default     = 3
}

variable "revision_mode" {
  description = "ACA revision mode: Single or Multiple (use Single on Express environments like indonesiacentral)."
  type        = string
  default     = "Single"
}

variable "tags" {
  description = "Common tags applied to all Azure resources."
  type        = map(string)
  default = {
    project    = "porto-azure-paas"
    module     = "modul-b"
    managed_by = "terraform"
  }
}
