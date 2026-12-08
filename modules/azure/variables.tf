variable "resource_group_name" {
  description = "Name of the Azure Resource Group for the lab."
  type        = string
  default     = "rg-porto-azure-lab"
}

variable "location" {
  description = "Azure region for all resources (e.g., southeastasia, eastus, japaneast)."
  type        = string
  default     = "indonesiacentral"
}

variable "vnet_cidr" {
  description = "Address space for the Virtual Network."
  type        = string
  default     = "10.0.0.0/16"
}

variable "staging_subnet_cidr" {
  description = "CIDR block for the staging subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "prod_subnet_cidr" {
  description = "CIDR block for the production subnet."
  type        = string
  default     = "10.0.2.0/24"
}

variable "staging_private_ip" {
  description = "Static private IP for the staging VM."
  type        = string
  default     = "10.0.1.10"
}

variable "prod_private_ip" {
  description = "Static private IP for the production VM."
  type        = string
  default     = "10.0.2.10"
}

variable "staging_vm_size" {
  description = "Azure VM SKU for the staging server."
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "prod_vm_size" {
  description = "Azure VM SKU for the production server."
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "admin_username" {
  description = "Linux admin username for SSH access."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for VM authentication (password login is disabled)."
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to access SSH (22) and Staging UAT (3000), e.g. YOUR_IP/32."
  type        = string
}

variable "tags" {
  description = "Common tags applied to all Azure resources."
  type        = map(string)
  default = {
    project    = "porto-azure-lab"
    managed_by = "terraform"
  }
}
