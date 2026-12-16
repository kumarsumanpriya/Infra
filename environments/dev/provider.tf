terraform {
  required_version = ">= 1.0.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
  }
  backend "azurerm" {
    use_cli          = false
    use_azuread_auth = true
  }
}

provider "azurerm" {
  features {}
}
