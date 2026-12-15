data "azurerm_resource_group" "oidc_check" {
  name = "rg-valley-idp-dev"
}

output "oidc_check_resource_group" {
  description = "Azure resource group read during the Terraform Cloud OIDC check."
  value       = data.azurerm_resource_group.oidc_check.name
}
