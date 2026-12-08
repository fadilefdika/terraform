terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Remote Backend + Blob Lease State Locking
  # Isi storage_account_name sesuai nama unik Storage Account yang dibuat di rg-tfstate.
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "sttfstateporto6322"
    container_name       = "tfstate"
    key                  = "azure-lab.terraform.tfstate"
  }
}

provider "azurerm" {
  resource_provider_registrations = "none"
  features {}
}
