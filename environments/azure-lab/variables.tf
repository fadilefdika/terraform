variable "resource_group_name" {
  description = "Azure Resource Group name for this lab."
  type        = string
  default     = "rg-porto-azure-lab"
}

variable "location" {
  description = "Azure region (e.g., southeastasia, eastus, japaneast)."
  type        = string
  default     = "indonesiacentral"
}

variable "staging_vm_size" {
  description = "VM SKU for staging."
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "prod_vm_size" {
  description = "VM SKU for production."
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "admin_username" {
  description = "SSH admin username."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key string (e.g., contents of ~/.ssh/id_ed25519.pub)."
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "Your public IP in CIDR notation (e.g., 203.0.113.10/32)."
  type        = string
}
