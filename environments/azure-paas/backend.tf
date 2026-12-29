terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }

  # Remote Backend + Blob Lease State Locking (terpisah dari azure-lab)
  backend "azurerm" {
    resource_group_name  = "rg-tfstate"
    storage_account_name = "sttfstateporto6322"
    container_name       = "tfstate"
    key                  = "azure-paas.terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}
