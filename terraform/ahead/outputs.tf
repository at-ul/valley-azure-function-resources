output "function_id" {
  value = module.function_app.function_app_id
}

output "function_hostname" {
  value = module.function_app.function_app_default_hostname
}

output "runtime_identity_id" {
  value = module.function_app.managed_identity_id
}

output "runtime_principal_id" {
  value = module.function_app.managed_identity_principal_id
}

output "private_endpoint_id" {
  value = module.function_app.private_endpoint_id
}

output "cosmos_grant_id" {
  value = one(values(azurerm_cosmosdb_sql_role_assignment.function_app)[*].id)
}
