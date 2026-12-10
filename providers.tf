terraform {
  required_providers {
    azurerm = {
      source  = "azurerm"
      version = "4.80.0"
    }
  }
}

provider "azurerm" {
  subscription_id = var.subscription_id

  features {}
}