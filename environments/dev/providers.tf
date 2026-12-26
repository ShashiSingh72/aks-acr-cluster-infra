terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  # Optional remote backend (recommended for isolated per-environment state)
  # backend "azurerm" {
  #   resource_group_name  = "rg-tfstate-dev"
  #   storage_account_name = "sttfstatedev001"
  #   container_name       = "tfstate"
  #   key                  = "dev.terraform.tfstate"
  # }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
