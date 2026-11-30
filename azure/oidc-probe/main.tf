terraform {
  required_version = ">= 1.5"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "= 4.81.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id                = "8ae72343-7bab-4f48-88d0-294356d13348"
  resource_provider_registrations = "none"
}

# This is deliberately a data-only plan. It validates connector authentication at the target scope.
data "azurerm_resource_group" "dev" {
  name = "rg-valley-idp-dev"
}

output "azure_resource_group" {
  value = data.azurerm_resource_group.dev.name
}
