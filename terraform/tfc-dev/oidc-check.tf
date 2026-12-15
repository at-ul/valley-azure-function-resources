data "azurerm_resource_group" "oidc_check" {
  name = "rg-valley-idp-dev"
}

output "oidc_check_resource_group" {
  description = "Resource group read by the workspace's Azure identity."
  value       = data.azurerm_resource_group.oidc_check.name
}
