terraform {
  backend "azurerm" {
    resource_group_name  = "rg-valley-idp-dev"
    storage_account_name = "vbidptf8ae72343"
    container_name       = "tfstate"
    key                  = "azure-functions/dev/payments-demo2.tfstate"
    use_azuread_auth     = true
  }
}
