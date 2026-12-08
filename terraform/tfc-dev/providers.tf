terraform {
  required_version = ">= 1.10, < 2.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 4.81.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id                 = "8ae72343-7bab-4f48-88d0-294356d13348"
  tenant_id                       = "cc9742cd-dcca-4219-abba-51ebf8d39cc6"
  resource_provider_registrations = "none"
  storage_use_azuread             = true
}
